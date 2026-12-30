# OpenWrtマニュアル

Linksys Velop WRT Pro 7（LN6001）のコミュニティファームウェアで、初回設定からLANの設計、障害の切り分け、ソースコードからのビルドまでを扱います。日本語版LuCIとOpenWrt 25.x以降のコマンドを併記しています。

## 目的別の読み方

OpenWrtが初めてなら、[MacでWebページを開くまでの流れ](37-architecture.md)からどうぞ。

- **初めて設定する**　ONUにルーターを直結する例。ストックファームウェアから移行するときだけ、27章の初回導入を行う。  
  [01 ONU、HGWとルーターの役割](01-mode.md) → [27 初回導入とアップグレード](27-upgrade.md) → [02 LuCIを開く、初回ログイン](02-login.md) → [03 日本語表示・時刻とSSH鍵](03-system.md) → [04 WANとIPv4 over IPv6](04-wan.md) → [07 SSIDと暗号化、接続先LAN](07-wifi.md)
- **ホームゲートウェイの下でルーターを使う**　ルーターを2台使うときは、上流と下流でLANのアドレス範囲が重ならないようにする。  
  [01 ONU、HGWとルーターの役割](01-mode.md) → [02 LuCIを開く、初回ログイン](02-login.md) → [03 日本語表示・時刻とSSH鍵](03-system.md) → [05 LANのアドレス変更と再接続](05-lan.md) → [04 WANとIPv4 over IPv6](04-wan.md) → [07 SSIDと暗号化、接続先LAN](07-wifi.md)
- **Wi-Fiの届く範囲を広げる**　上流ルーターを残し、LANケーブルを引いてAPを増設する。8章では移動時の接続先を確認する。  
  [01 ONU、HGWとルーターの役割](01-mode.md) → [02 LuCIを開く、初回ログイン](02-login.md) → [03 日本語表示・時刻とSSH鍵](03-system.md) → [06 有線でアクセスポイントを増設](06-ap.md) → [07 SSIDと暗号化、接続先LAN](07-wifi.md) → [08 別の部屋へWi-Fiを延ばす](08-roam.md)
- **ゲストWi-Fiを追加する**　LN6001の専用画面で設定する場合。上流に保護したい機器がある場合や、手動設定を使う場合は14章へ。  
  [17 ゲスト・IoT・仕事用のWi-Fi](17-segments.md)
- **カメラを家庭内LANから分ける**　手動で設定する。14章でネットワークを作り、16章で転送を制限する。プリンターが必要な構成だけ18章を追加する。  
  [14 カメラ用ブリッジを手動で作る](14-bridge.md) → [16 ファイアウォールと上流LANの遮断](16-firewall.md) → [18 プリンター1台への印刷だけを許可](18-printer.md)
- **MacのAIに設定を頼む**　SSHの接続先と鍵を確認し、変更案を読んでから、カメラ用のWi-Fiを分離する。  
  [03 日本語表示・時刻とSSH鍵](03-system.md) → [41 MacでSSH公開鍵を作って登録](41-ssh.md) → [28 MacのAIからカメラ用Wi-Fiを設定](28-ai.md)
- **外出先から自宅のNASを使う**　19章で接続方法を選ぶ。WireGuardなら20章、Tailscaleで経路を広告するなら21章へ。  
  [19 NASへ接続するVPNを選ぶ](19-vpn.md)
- **コミュニティ版を更新する**　追加したパッケージと設定を控え、アップグレード後に起動状態と通信を調べる。  
  [25 apkでパッケージを追加・削除](25-packages.md) → [26 設定と自作ファイルのバックアップ](26-backup.md) → [27 初回導入とアップグレード](27-upgrade.md) → [36 アドレスを出さずに状態を確認](36-status.md)

手元のネットワークに問題が起きている場合は、[つながらないときの切り分け](31-diagnose.md)から。用語とコマンドは[早見表](32-reference.md)で引けます。

## 機器をつなぐ

- [01　ONU、HGWとルーターの役割](01-mode.md)
- [02　LuCIを開く、初回ログイン](02-login.md)
- [03　日本語表示・時刻とSSH鍵](03-system.md)
- [04　WANとIPv4 over IPv6](04-wan.md)
- [05　LANのアドレス変更と再接続](05-lan.md)
- [06　有線でアクセスポイントを増設](06-ap.md)

## Wi-Fiとアドレス配布

- [07　SSIDと暗号化、接続先LAN](07-wifi.md)
- [08　別の部屋へWi-Fiを延ばす](08-roam.md)
- [09　DHCP予約と配布範囲](09-dhcp.md)
- [10　NASとプリンターの名前解決](10-dns.md)
- [11　IPv6の経路、PD、RA、DHCPv6](11-ipv6.md)
- [12　静的ルートとメトリック](12-route.md)

## LANの分離と通信制御

- [13　UCIの保存・適用・取り消し](13-uci.md)
- [14　カメラ用ブリッジを手動で作る](14-bridge.md)
- [15　VLANを別のAPへ延ばす](15-vlan.md)
- [16　ファイアウォールと上流LANの遮断](16-firewall.md)
- [17　ゲスト・IoT・仕事用のWi-Fi](17-segments.md)
- [18　プリンター1台への印刷だけを許可](18-printer.md)

## VPNと回線の運用

- [19　NASへ接続するVPNを選ぶ](19-vpn.md)
- [20　WireGuardの経路と転送許可](20-wireguard.md)
- [21　TailscaleでNASへの経路を広告](21-tailscale.md)
- [22　SuricataとAdblockを使う](22-filter.md)
- [23　mwan3で予備回線に切り替える](23-mwan.md)
- [24　SQMの帯域と通話中の遅延](24-sqm.md)

## 更新・保守・開発

- [25　apkでパッケージを追加・削除](25-packages.md)
- [26　設定と自作ファイルのバックアップ](26-backup.md)
- [27　初回導入とアップグレード](27-upgrade.md)
- [28　MacのAIからカメラ用Wi-Fiを設定](28-ai.md)
- [29　ソースコードからビルドする](29-build.md)

## 困ったときに調べる

- [30　ログと起動状態を時刻から追う](30-logs.md)
- [31　つながらないときの切り分け](31-diagnose.md)
- [32　用語・ポート番号・コマンド早見表](32-reference.md)
- [33　ポート転送とDNAT](33-port.md)
- [34　tcpdumpでWANとLANを見比べる](34-capture.md)
- [35　procdで自作サービスを管理する](35-service.md)
- [36　アドレスを出さずに状態を確認](36-status.md)

## OpenWrtの仕組みと運用

- [37　OpenWrtの構成とWeb通信の流れ](37-architecture.md)
- [38　ubusでnetifdの稼働状態を読む](38-netifd.md)
- [39　空き容量とメモリーの読み方](39-storage.md)
- [40　大きな転送だけ止まるときのMTU](40-mtu.md)
- [41　MacでSSH公開鍵を作って登録](41-ssh.md)
- [42　ARPとFDBから接続ポートを調べる](42-neigh.md)

## 検証環境とサンプル

[通信試験の構成と再現方法](lab/README.md)　[状態表示](lab/status.sh)　[VLANの実験](lab/vlan.sh)　[パスMTU](lab/pmtu.sh)　[ARPとFDB](lab/neigh.sh)

LN6001の実機画面と、OpenWrt 25.12.7の仮想環境で撮影した画面を区別しています。仮想環境での試験は、各社の回線の開通や実機の無線性能を示すものではありません。

## Qiitaの関連記事

- [初回導入とアップグレードで設定を残す条件](https://qiita.com/ikm-san/items/6300d3993bc8be636c55)
- [楽天ひかりのクロスパスを設定する](https://qiita.com/ikm-san/items/fa5ed777569c19a01d16)
- [DHCP予約を一つだけ取り消す](https://qiita.com/ikm-san/items/bc0a6ab9ce86c4108533)
