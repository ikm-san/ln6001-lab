# 設定はあるのに動いていない。netifdの状態をubusで調べる

［ネットワーク］→［インターフェース］に項目があるのに、IPv4アドレスが表示されない。こんなとき、設定ファイルを書き直す前に、稼働中のインターフェースを調べたい。

OpenWrtでは `netifd` がネットワークの状態を管理する。`ubus` を使うと、別のプログラムからその状態を問い合わせられる。ここではSSHでログインし、`lan` を例に現在の状態を読む。設定は変更しない。

## インターフェース名とデバイス名を調べる

```sh
uci -q get network.lan.proto
uci -q get network.lan.device
ubus list network.interface.lan
```

`static`、`br-lan`、`network.interface.lan` と出た場合、固定アドレスを使う設定があり、デバイスは `br-lan`、稼働状態を問い合わせる窓口は `network.interface.lan` だ。設定項目を省略できる構成もあるため、値が空ならLuCIで名前とプロトコルを確認する。

次はネットワークの現在の値を取り出す。状態を丸ごと表示するとアドレスやDNSなどが含まれるので、必要なフィールドだけを指定する。

```sh
if state=$(ubus call network.interface.lan status); then
    for k in up available pending proto device l3_device; do
        v=$(jsonfilter -s "$state" -e "@.$k")
        printf '%s=%s\n' "$k" "${v:-（項目なし）}"
    done
else
    echo 'lan の状態を取得できません' >&2
fi
```

|項目|確認できること|
|---|---|
|up|インターフェースが稼働状態か|
|available|必要なデバイスなどの条件がそろい、利用可能と判断されているか|
|pending|起動処理の途中か|
|proto|管理中のプロトコル|
|device|設定の土台になるデバイス|
|l3_device|稼働中にIPパケットを扱うデバイス。未稼働時には項目自体がないことがある|

`available=true` と `up=false` は両立する。手動で停止したインターフェースが一例だ。反対に `up=true` でも、DNSや上位回線の疎通まではわからない。

## 同じインターフェースを停止すると何が変わるか

テスト用に `labobs` を作り、仮想デバイス `lab-status` を割り当てた。管理用の `lan` とは独立しており、物理ポートにはつながっていない。

![中央のlabobsが稼働中。デバイスはlab-statusで、IPv4に192.168.78.1/24が表示される](images/lab-obs-up.png)
*画像の出典：仮想環境 · OpenWrt 25.12.7*

![同じlabobsを停止した後。設定の行とデバイス名は残り、稼働時間とIPv4の表示がなくなる](images/lab-obs-down.png)
*画像の出典：仮想環境 · OpenWrt 25.12.7*

|操作|up|available|l3_device|デバイスのIPv4アドレス数|
|---|---|---|---|---:|
|反映して起動|true|true|lab-status|1|
|停止|false|true|項目なし|0|
|再度起動|true|true|lab-status|1|

停止・起動は検証用のインターフェースだけで行った。管理に使う `lan` を停止すると、SSHもLuCIも使えなくなることがある。

## 設定と稼働状態が合わないとき

- `uci get` で変更後の値が出るのに画面が変わらない場合は、[UCIの保留中の変更](13-uci.md)を確認する。LuCIのセッションとSSH側の保留内容は別に扱う。
- `ubus list` で見つからなければ、インターフェース名とネットワーク設定を反映したかを確認する。`wan` と `wan6` は別の名前だ。
- `up=false` が続く場合は、LuCIで停止中か、上流のアドレス配布や回線認証を待っているかを[システムログ](30-logs.md)と照合する。
- `up=true` で端末だけ失敗するときは、[端末の経路とDNS](31-diagnose.md)に戻る。

[netifdのstatus応答の実装](https://github.com/openwrt/netifd/blob/cbb83a1857407a28a63dc09412a1f209195914ef/ubus.c)　[OpenWrtのネットワーク照会関数](https://github.com/openwrt/openwrt/blob/v25.12.7/package/base-files/files/lib/functions/network.sh)

<!-- manual:nav -->

---

[前章　OpenWrtの構成とWeb通信の流れ](37-architecture.md)　・　[目次](README.md)　・　[次章　空き容量とメモリーの読み方](39-storage.md)
