# LuCIの項目名から、UCIの設定ファイルと確認コマンドを引く

「インターフェース」は画面によって指す対象が異なる。たとえば `wan` という論理インターフェースが `upl1` を使い、`wan` ゾーンに所属する構成では、回線の起動を調べる名前と、パケットを数える名前を使い分ける。

## LuCIで開いている画面から探す

|画面やタブ|設定する項目|該当する手順|
|---|---|---|
|インターフェース|アドレスと接続方式|[回線の設定](04-wan.md)・[LANの変更](05-lan.md)・[IPv6](11-ipv6.md)|
|デバイス|LANポートの所属|[ブリッジ](14-bridge.md)・[VLAN](15-vlan.md)|
|ワイヤレス|SSIDごとの接続先|[暗号化とネットワーク](07-wifi.md)・[AP増設](08-roam.md)|
|DHCPサーバー、DHCP|配布範囲、固定割り当て|[DHCP予約](09-dhcp.md)|
|DNS|ローカルドメインとホスト名|[名前解決](10-dns.md)|
|ファイアウォール|ゾーン、転送、宛先ポート|[上流LANの遮断](16-firewall.md)・[印刷のみ許可](18-printer.md)・[ポート転送](33-port.md)|
|システム|時刻、ログ、起動時の挙動|[時刻](03-system.md)・[ログと起動状態](30-logs.md)|
|管理|SSHの認証|[Macで鍵を作成して登録](41-ssh.md)|
|ソフトウェア|追加したパッケージ|[apkとLuCI](25-packages.md)・[空き容量](39-storage.md)|
|バックアップ/フラッシュ|設定ファイルとイメージ|[保存対象](26-backup.md)・[更新](27-upgrade.md)|

## 何を調べたいかで選ぶ

|対象|どこにあるか|SSHで読む例|
|---|---|---|
|システムのホスト名|`/etc/config/system`|`uci get 'system.@system[0].hostname'`|
|LANの接続方式|`/etc/config/network`|`uci get network.lan.proto`|
|LANのL2デバイス|`/etc/config/network`|`uci get network.lan.device`|
|WANの稼働状態|netifd|`ifstatus wan \| jsonfilter -e '@.up'`|
|送信時のL3デバイス|netifd|`ifstatus wan \| jsonfilter -e '@.l3_device'`|
|Wi-Fiの接続先|`/etc/config/wireless`|`uci get 'wireless.@wifi-iface[0].network'`|
|DHCPの開始位置|`/etc/config/dhcp`|`uci get dhcp.lan.start`|
|DNSのローカルドメイン|`/etc/config/dhcp`|`uci get 'dhcp.@dnsmasq[0].domain'`|
|ファイアウォールの構文|`/etc/config/firewall`|`fw4 check`|
|起動時のサービス|`/etc/init.d/`|`/etc/init.d/dnsmasq enabled`|
|手動で追加した保存対象|`/etc/sysupgrade.conf`|`sysupgrade -l`|
|パッケージ|apk|`apk info -e dnsmasq`|

`@wifi-iface[0]` は先頭のWi-Fi設定を指す。目的のSSIDが先頭とは限らない。設定項目が存在しない場合は既定値や自動生成も確認する。ファイル全体やログには機密情報が混在するので、問い合わせる項目を限定する。

## 混同しやすい名前

|用語|このマニュアルでの意味|
|---|---|
|LuCI|ブラウザーからOpenWrtを設定する管理画面|
|UCI|設定をパッケージ、セクション、オプション単位で扱う仕組み|
|ubus|サービス間で状態の取得や操作に使われる仕組み|
|netifd|ネットワークの設定を反映し、デバイスや接続の状態を管理するプロセス|
|dnsmasq|この例でDNSとDHCPv4を受け持つプロセス|
|odhcpd|この例でLANへのRA送信やDHCPv6を受け持つプロセス|
|fw4、nftables|前者が設定からルールを生成し、後者の仕組みでカーネルが処理する|
|procd|OpenWrtの起動や常駐プロセスの管理を担当する仕組み|
|ブリッジ|複数のポートを同じL2ネットワークとしてつなぐデバイス|
|PVID|ポートで受信したタグなしフレームを分類するVLAN ID|
|ゾーン|ファイアウォールで同じ方針を適用するネットワークのまとまり|
|PD|上流から下流ルーターへのIPv6プレフィックスの委任|
|RA|ルーターがLAN上の端末へプレフィックスやデフォルトルーターなどを知らせるICMPv6のメッセージ|

## 表示が食い違うときの参照先

- 機能ごとの関係を確認するなら[Webページを開くまで](37-architecture.md)。
- 設定済みでも動かないときは[netifdの稼働状態](38-netifd.md)、更新時の容量不足は[一時領域と書き込み先](39-storage.md)。
- 小さな通信だけ通る場合は[MTU](40-mtu.md)、端末がどこにつながったかは[ARPとFDB](42-neigh.md)。
- SSH接続の警告や鍵の違いは[ホスト鍵と公開鍵](41-ssh.md)。

## ポート番号をルールに書く前に

|用途|このマニュアルの宛先ポート|注意点|
|---|---|---|
|DNS|UDP・TCP 53|ルーター自身が受けるか、別のDNSへ転送するか|
|DHCPv4|サーバーUDP 67、端末UDP 68|端末の初回送信はアドレス取得前|
|DHCPv6|サーバーUDP 547、端末UDP 546|デフォルトルーターの通知にはRAを使う|
|SSH|TCP 22|実際の待ち受けと管理元の範囲を確認|
|Web|TCP 80、443|HTTP/3で使うUDP 443は別の通信|
|IPP|TCP 631|プリンターの自動検出と印刷は別|
|SMB|TCP 445|LAN内またはVPN内で利用する|
|WireGuard|UDP 51820|この例の指定値。外側とトンネル内の通信を分ける|

表は調査に使う値を並べたものだ。許可するのは必要な送信元から必要な宛先へ向かう通信だけにする。[受信と転送の設定](16-firewall.md)に具体例がある。

<!-- manual:nav -->

---

[前章　つながらないときの切り分け](31-diagnose.md)　・　[目次](README.md)　・　[次章　ポート転送とDNAT](33-port.md)
