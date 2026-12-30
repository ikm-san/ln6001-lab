# 自作スクリプトをprocdから起動し、止められるか確かめる

SSHで起動したスクリプトを、ログアウトした後もOpenWrtルーターで動かしたい。最初に、LuCIの［スタートアップ］や `/etc/init.d/` から起動と停止を管理できる形にする。

ここではログへ1行記録し、最長30分待つだけのプログラムを使う。作業中にネットワークを変更せず、再起動時の自動起動も有効にしない。

## プログラムと起動手順を分ける

検証機で `/tmp/manual-reader` と `/etc/init.d/manualreader` が存在しないことを確認する。同名のファイルがある場合は上書きせず、両方の名前を変える。

`/tmp/manual-reader` の内容は次の3行だ。最後の `exec` でシェルを待機プロセスに置き換える。プログラム自身はバックグラウンドに移らず、procdから見える状態で動かす。

```sh
#!/bin/sh
logger -t manualreader 'start-lab'
exec sleep 1800
```

次は `/etc/init.d/manualreader` に保存する起動スクリプトだ。

```sh
#!/bin/sh /etc/rc.common
START=97
USE_PROCD=1
start_service() {
    procd_open_instance
    procd_set_param command /tmp/manual-reader
    procd_set_param stdout 1
    procd_set_param stderr 1
    procd_close_instance
}
```

`procd_open_instance` から `procd_close_instance` までが一つの実行単位だ。`command` に実行ファイルと引数を渡す。ここでは起動に失敗した際に再起動を繰り返さないよう、`respawn` は指定していない。

## 起動する前と後で何が変わるか

```sh
chmod 700 /tmp/manual-reader /etc/init.d/manualreader
/etc/init.d/manualreader status
/etc/init.d/manualreader start
/etc/init.d/manualreader status
/etc/init.d/manualreader enabled && echo enabled || echo disabled
logread -e manualreader | tail -n 1
```

`status` は停止中には成功以外の終了ステータスを返すことがある。各行を順番に実行する。実際に起動した後は、次のコマンドからも実行状態を確認できた。

```sh
ubus call service list '{"name":"manualreader"}' | jsonfilter -e '@.manualreader.instances[*].running'
```

|操作|status|enabled|
|---|---|---|
|起動前|inactive|disabled|
|start後|running|disabled|
|stop後|inactive|disabled|

手動で開始しても、次回起動時の設定は変わらなかった。常用する場合はプログラムを `/tmp` 以外の永続化される場所へ移し、`command` も変更する。サービスの起動順と回線開通の順序は一致するとは限らない。ネットワークを使う処理には、接続できなかった場合の動作も用意する。

## 試験を終える

```sh
/etc/init.d/manualreader stop
/etc/init.d/manualreader status
```

`inactive` を確認してから、自分で作った2ファイルだけを削除する。本番用に残すものがあれば[バックアップ対象](26-backup.md)を確認する。

[procdのシェル関数](https://github.com/openwrt/openwrt/blob/v25.12.7/package/system/procd/files/procd.sh) ・ [rc.common](https://github.com/openwrt/openwrt/blob/v25.12.7/package/base-files/files/etc/rc.common)

<!-- manual:nav -->

---

[前章　tcpdumpでWANとLANを見比べる](34-capture.md)　・　[目次](README.md)　・　[次章　アドレスを出さずに状態を確認](36-status.md)
