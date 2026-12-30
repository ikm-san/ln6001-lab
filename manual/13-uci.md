# LuCIとSSHで同じ設定を扱う。UCIの保存と適用

LuCIでDHCPの開始位置を変更した。別の画面で確認すると値は新しい。それでも以前のアドレスが割り当てられる。どの段階まで変更が進んだのか、UCIとdnsmasqの両方から調べる。

## まず一つの値を読む

```sh
uci get dhcp.lan.start
uci get dhcp.lan.limit
uci changes dhcp
```

`dhcp.lan.start` の先頭は設定ファイル `/etc/config/dhcp`、中央は名前付きセクション `lan`、最後はオプション `start` を指す。`limit` は配布する個数だ。`uci get dhcp.lan` でセクションの型も読める。

`@host[0]` のような表記は、同じ型のセクションを先頭から数えた位置だ。行を削除すると番号が動く。予約を変更する前には、対象の端末名や割り当て先を再度確認する。

![LuCIでLANのDHCP開始位置と配布数を設定する](images/lab-range.png)
*画像の出典：仮想環境 · OpenWrt 25.12.7*

## 保存前に止めてみる

以下は `192.168.1.0/24` の検証用LANでの例。先に `uci changes dhcp` が空であることと、LuCIの未適用変更がないことを確認する。別の人やAIが同じ設定を編集中なら作業を分ける。

```sh
uci set dhcp.lan.start='120'
uci set dhcp.lan.limit='30'
uci changes dhcp
uci get dhcp.lan.start
```

この時点で `uci get` には `120` が返る。取り消すなら、次の2行で指定した項目だけを戻せる。

```sh
uci revert dhcp.lan.start
uci revert dhcp.lan.limit
```

ここで取り消した場合は、もう一度設定してから次に進む。

## commitした後、何が変わるか

```sh
uci commit dhcp
/etc/init.d/dnsmasq reload
```

OpenWrt 25.12.7の検証環境で、コマンドの実行を一段ずつ止めて比較した。

|段階|uci get|保存ファイル|dnsmasq用の生成ファイル|
|---|---:|---:|---|
|変更前|100|100|100〜249|
|set後|120|100|100〜249|
|commit後|120|120|100〜249|
|reload後|120|120|120〜149|

`commit dhcp` は `dhcp` 内の保留中の変更をまとめて保存する。変更後に読むサービスは項目によって異なる。この例ではDHCPv4を配るdnsmasqを再読み込みした。LuCIの［保存して適用］を使う場合は、この手順をSSHから重ねる必要はない。

## 設定を戻す境目

保存した後は `revert` で前の値には戻らない。検証例では `start` を `100`、`limit` を `150` に再設定し、保存と再読み込みを行う。実際のルーターでは最初に控えた値を使う。元々なかった設定項目は追加した項目だけを削除する。

手元の端末が同じアドレスを使い続けることもある。新旧の配布範囲が重なる場合、端末1台の結果だけで変更の成否は判定できない。[DHCPの配布範囲と予約](09-dhcp.md)も合わせて確認する。

[OpenWrtのUCI](https://github.com/openwrt/uci) ・ [dnsmasqの設定生成処理](https://github.com/openwrt/openwrt/blob/v25.12.7/package/network/services/dnsmasq/files/dnsmasq.init)

<!-- manual:nav -->

---

[前章　静的ルートとメトリック](12-route.md)　・　[目次](README.md)　・　[次章　カメラ用ブリッジを手動で作る](14-bridge.md)
