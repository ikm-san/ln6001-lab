# Linksys Velop WRT Pro 7 LN6001 OpenWrt Community Firmware

## 日本語

Linksys Velop WRT Pro 7（LN6001 / MBE70WRT）向けの最新の **OpenWrt コミュニティーファームウェア**です。OpenWrt SNAPSHOT（`396cb9911d`）をベースにしています。

[Suricata](https://suricata.io/)と[Emerging Threats Open](https://rules.emergingthreats.net/open/)を活用したネットワーク保護機能に対応。IoT機器やホームネットワーク向けに選定した検知ルールで、既知のマルウェア通信やボットネット活動、ネットワーク機器を狙う攻撃を検知します。機能を有効にすると、選定した高確度の検知ルールに基づいて不正な通信を自動遮断。不審な通信や遮断イベントは、ルーターの管理画面で確認できます。また、[Threat Intelligence Feeds (TIF) DNS Blocklist - mini version](https://github.com/hagezi/dns-blocklists#tifmini)を活用したWEBフィルタリングにてフィッシング詐欺、マルウェア、スパイウェアなどの悪意のあるドメインなどを自動的に遮断します。有料の脅威情報サブスクリプションは不要です。 ※IPS/IDS及びWebフィルタリング機能はインターネット設定実施後に有効化してください。

LuCI の「ネットワーク」→「ネットワークの分離」で、AI 機器用、IoT 機器用、ゲスト用、仕事用の Wi-Fi を個別に有効にできます。各ネットワークには専用の IPv4 サブネットがあり、インターネットへの接続を許可し、家庭内 LAN へのアクセスと端末同士の通信を制限します。ゲスト用には、接続時に利用者の同意を求める認証ページも設定できます。この機能を有効にすると、認証ページの停止中はゲストがインターネットを利用できません。

AI 機器と IoT 機器は、有線でも接続できます。親機と子機で、LAN1 と LAN3 の接続先をそれぞれ選べます。割り当てを変更したら、接続した機器の IP アドレスを再取得してください。管理用のパソコンには LAN2 を使います。IPv6 のプレフィックスが /64 の 1 つだけの場合は、メイン LAN で IPv6 を使い、AI と IoT は IPv4 でインターネットに接続します。

メイン LAN のスマートフォンから IoT 機器を操作する場合は、親機の「ネットワーク」→「信頼する端末」で 2 台の MAC アドレスを登録し、「通信を許可する」にチェックを入れます。AirPlay や HomeKit の機器を探す場合は「スマートホーム機器の検出」にもチェックを入れ、「保存＆適用」を押します。どちらも初期設定では無効です。IoT 機器は応答できますが、メイン LAN への通信を開始できません。AI 機器は対象外です。同じネットワークへの接続が必要な機器は、スマートフォンと同じ LAN でお使いください。

Suricata で検査する LAN ゾーンを選べます。IoT 機器だけを検査するには、LAN インターフェースの個別選択を解除し、LAN ゾーンで `IoT (ln_iot)` だけを選びます。適用後、メイン LAN が検査対象に含まれていないことを確認してください。通知のみの場合は IDS、検知ルールに応じて通信を遮断する場合は IPS を選びます。

### 主な機能

- **VPN 接続に対応：** [WireGuard](https://www.wireguard.com/)、[Tailscale](https://github.com/tailscale/tailscale)、IPsec を利用可能。
- **IPoE 接続に対応。**
- **地域に合わせた Wi-Fi：** 国・地域別 Wi-Fi パッケージと、工場出荷時のキャリブレーションを使用。
- **IoT 機器の保護：** 不審な通信の検知・防御を支援する IPS/IDS（不正侵入防止・不正侵入検知システム）。
- **[Adblock](https://github.com/openwrt/packages/blob/master/net/adblock/README.md)に対応。**

使ってみた感想、不具合の報告、改善のアイデアをぜひお寄せください。
OpenWrt のコミュニティーと、LN6001 の開発・テストに協力してくださる皆さんに感謝します。

### リリース情報

| 項目 | 内容 |
| --- | --- |
| バージョン | [270102](https://github.com/ikm-san/ln6001-community/releases/tag/270102) |
| 対応モデル | Linksys LN6001 / MBE70WRT |
| OpenWrt | `SNAPSHOT 396cb9911d` |
| Linux カーネル | `6.18.71` |
| Auto-IPoE | `26.12.28` |

### ダウンロード

| 現在のファームウェア | ダウンロード | 設定を保持する |
| --- | --- | --- |
| Linksys のストックファームウェア | [factory.bin](https://github.com/ikm-san/ln6001-community/releases/download/270102/openwrt-qualcommbe-ipq95xx-linksys_ln6001-squashfs-factory.bin) | チェックを外す |
| Community Firmware 261228 / 261230 / 261231 / 270101 | [sysupgrade.bin](https://github.com/ikm-san/ln6001-community/releases/download/270102/openwrt-qualcommbe-ipq95xx-linksys_ln6001-squashfs-sysupgrade.bin) | チェックを入れたまま |

事前に[インストール手順（英語）](https://github.com/ikm-san/ln6001-community/blob/270102/patches/files/community/release/INSTALL.md)を読み、[SHA256SUMS](https://github.com/ikm-san/ln6001-community/releases/download/270102/SHA256SUMS) でダウンロードしたファイルを確認してください。

### バックアップパーティションについて

LN6001 には、OS 起動用のパーティションが 2 つあります。A 側からファームウェアを更新すると B 側に書き込まれ、次に B 側から更新すると A 側が上書きされます。[復旧手順](https://github.com/ikm-san/ln6001-community/blob/270102/patches/files/community/release/ROLLBACK.md)

### インストール・アップデート

#### Linksys のストックファームウェアからの初回インストール

1. ルーターが **LN6001 / MBE70WRT** であることを確認します。
2. 設定のバックアップが必要な場合は保存し、ルーターにパソコンを有線で接続します。
3. ストックファームウェアの LuCI で **システム → バックアップ / ファームウェア更新** を開きます。
4. ファイル名の末尾が `-factory.bin` のファイルを選択し、**設定を保持する（Keep settings）** のチェックを外します。
5. 更新を開始し、再起動が完了するまで電源を切らずに待ちます。
6. パソコンの DHCP リースを更新し、[http://192.168.1.1/](http://192.168.1.1/) を開きます。
7. 本体底面のラベルに記載された工場出荷時の管理者パスワードで `root` としてログインし、
   root パスワードを変更します。
8. **ネットワーク → 無線**で国コード、チャンネル、帯域幅、送信出力を確認します。

Wi-Fi のパスフレーズは管理者パスワードと異なる場合があります。本体底面のラベルで確認してください。

#### Community Firmware からのアップデート

261228、261230、261231、270101 のいずれからでも 270102 に直接更新できます。LuCI の **システム → バックアップ / ファームウェア更新** で、ファイル名の末尾が `-sysupgrade.bin` のファイルを選びます。**設定を保持する（Keep settings）** にチェックを入れたまま更新してください。

メッシュをお使いの場合は、子機の LAN1 と LAN3 からケーブルを抜き、管理用のパソコンを LAN2 に接続します。子機を先に更新し、親機に再接続してから親機を更新してください。ペアリングのやり直しは不要です。

270102 では、マルチ WAN（mwan3）は標準で無効です。複数の回線をお使いの場合は、更新後に設定を確認してから **システム → スタートアップ** で有効にしてください。

#### Linksys のストックファームウェアに戻すには

LN6001-JP では、261230 以降の LuCI から Linksys のストックファームウェア 1.2.0.15 に戻せます。Linksys からダウンロードした `.img` ファイルをそのまま使います。Community Firmware の設定は消去されます。[復旧手順](https://github.com/ikm-san/ln6001-community/blob/270102/patches/files/community/release/ROLLBACK.md)

### Bluetooth を使ったメッシュの設定（LN6001-JP）

1. 第三者が近くにいない場所で、新規インストール直後または初期化直後の子機を親機のそばに置きます。親機の LAN4 と、子機の WAN、LAN1、LAN3、LAN4 は空けておきます。
2. 子機の初回起動から 5 分以内に、**親機の WPS ボタンだけを短く 1 回**押します。子機は自動で接続します。設定の反映中は Wi-Fi が一時的に切断されます。
3. LuCI の「ステータス」→「メッシュ」で接続を確認します。通信が途中で切れた場合は、ペアリングが終了してから親機の WPS ボタンをもう一度短く押してください。最初の 5 分間に合計 3 回まで試せます。再起動しても受付時間は延長されません。

Bluetooth では近くの機器の所有者までは確認できません。1 組ずつ設定してください。操作をキャンセルした場合や複数の親機を検出した場合は、受付を終了します。

2 台目、3 台目の子機は 1 台ずつ追加します。子機の初回起動から 5 分以内に、親機の「ステータス」→「メッシュ」で「子機を追加」を選ぶか、親機の WPS ボタンを 3～8 秒間押してから離します。子機の操作は不要です。

子機の「メッシュ」画面で LAN1 と LAN3 が「端末専用」と表示されたら、パソコンなどを有線で接続できます。LAN2 は子機の管理用です。親機と有線でつなぐ場合は、親機と 1 台目の子機の LAN4 同士を接続してください。LAN1 と LAN3 を親機につなぐとループが発生するおそれがあります。

親機と子機の間の MLO 接続では、利用可能なチャンネルに応じて 5 GHz 帯で最大 160 MHz、6 GHz 帯で最大 320 MHz の帯域幅を使用できます。「ステータス」→「メッシュ」で、接続中の周波数帯、各帯域のチャンネル幅、Wi-Fi 設定の同期状況を確認できます。チャンネル幅の自動調整は初期設定では無効です。

802.11k/v/r に対応しています。どのアクセスポイントにいつ切り替えるかは端末が判断します。

### SQM（CAKE）

「ネットワーク」→「IPoE 向け SQM プリセット」に下りと上りの実測値を入力すると、設定する速度の目安を確認できます。

初期設定では無効です。使う場合は、親機の LuCI で「ネットワーク」→「SQM QoS」を開きます。WAN インターフェースを確認し、下りと上りの速度をそれぞれ実測値より少し低い値に設定してから有効にしてください。単位は kbit/s です。子機では無効のままにします。

### 関連プロジェクト・フィルターリスト

本リリースを支える OSS プロジェクトとフィルターの提供元です。
各プロジェクトの皆さんに感謝します。

| プロジェクト・フィルター | 主な役割 |
| --- | --- |
| [OpenWrt](https://openwrt.org/) | ファームウェアの基盤 |
| [LuCI](https://github.com/openwrt/luci) | Web 管理画面 |
| [Suricata](https://suricata.io/) | IPS/IDS |
| [Emerging Threats Open](https://rules.emergingthreats.net/open/) | 脅威検知ルール |
| [OpenWrt adblock](https://github.com/openwrt/packages/blob/master/net/adblock/README.md) | DNS ベースの広告ブロック |
| [HaGeZi TIF mini](https://github.com/hagezi/dns-blocklists#tifmini) | 悪意のあるドメインのブロックリスト |
| [WireGuard](https://www.wireguard.com/) | VPN |
| [Tailscale](https://github.com/tailscale/tailscale) | VPN クライアント |

### 補足

- このリリースは **LN6001 / MBE70WRT 専用**です。
- LuCIのファームウェア更新メニューよりインストール可能です。raw `mtd`
  書き込みや強制 `sysupgrade` は対象外です。

[ソースコード](https://github.com/ikm-san/ln6001-community) · [関連ライセンス](https://github.com/ikm-san/ln6001-lab/blob/main/LICENSES.md)

---

## English

This is the latest **OpenWrt Community Firmware** for the Linksys Velop WRT Pro 7
(LN6001 / MBE70WRT), based on OpenWrt SNAPSHOT (`396cb9911d`).

Network protection uses [Suricata](https://suricata.io/) and [Emerging Threats Open](https://rules.emergingthreats.net/open/), with detection rules
selected for IoT devices and home networks. These rules help detect known malware
traffic, botnet activity, and attacks targeting network devices. When enabled,
the feature automatically blocks malicious traffic based on selected
high-confidence detection rules. You can review suspicious traffic and blocking
events in the router's administration interface.

Web filtering uses the [Threat Intelligence Feeds (TIF) DNS Blocklist - mini version](https://github.com/hagezi/dns-blocklists#tifmini) to automatically block malicious domains associated with phishing,
malware, spyware, and other threats. No paid threat intelligence subscription
is required.

**Enable IPS/IDS and web filtering after completing your Internet connection setup.**

In LuCI, open **Network → Network segments** to enable separate Wi-Fi networks for AI devices, IoT devices, guests, and work. Each network has its own IPv4 subnet and allows Internet access while restricting access to your home LAN and communication between clients. You can also require guests to accept a prompt before going online. With this option enabled, guests lose Internet access if the captive portal stops.

On either node, assign LAN1 or LAN3 to an enabled AI or IoT network for wired devices. Renew the device’s address after moving it. Keep LAN2 for management. If your provider delegates only one IPv6 /64, the main LAN keeps it. AI and IoT use IPv4 for Internet access in that case.

To control an IoT accessory from a phone on the main LAN, open **Network → Trusted Devices** on the main router. Enter both MAC addresses and select **Allow access**. Select **Smart Home Discovery** if you need AirPlay or HomeKit discovery, then click **Save & Apply**. Both options are off by default. The phone can start TCP and UDP connections to the accessory on any port. The accessory can reply but cannot initiate connections to the main LAN. AI devices stay isolated. Keep accessories that require the same subnet on the same LAN as the phone.

Choose which LAN zones Suricata inspects. For IoT-only inspection, clear individual LAN interface selections and choose only `IoT (ln_iot)` under LAN zones. Apply the settings and confirm the main LAN is absent from the active interfaces. Choose IDS for alerts or IPS to also block traffic that matches selected rules.

### Highlights

- **VPN ready:** [WireGuard](https://www.wireguard.com/), [Tailscale](https://github.com/tailscale/tailscale), and IPsec support.
- **IPoE ready.**
- **Wi-Fi for your region:** Uses Wi-Fi packages for your country or region and factory calibration data.
- **Protection for IoT devices:** IPS/IDS (intrusion prevention and intrusion detection systems) helps detect and block suspicious network traffic.
- **[Adblock](https://github.com/openwrt/packages/blob/master/net/adblock/README.md) support.**

Feedback, bug reports, and ideas are welcome. Thanks to the OpenWrt community
and everyone helping develop and test LN6001 support.

### Release information

| Item | Value |
| --- | --- |
| Version | [270102](https://github.com/ikm-san/ln6001-community/releases/tag/270102) |
| Supported models | Linksys LN6001 / MBE70WRT |
| OpenWrt | `SNAPSHOT 396cb9911d` |
| Linux kernel | `6.18.71` |
| Auto-IPoE | `26.12.28` |

### Download

| Current firmware | Download | Keep settings |
| --- | --- | --- |
| Stock Linksys firmware | [factory.bin](https://github.com/ikm-san/ln6001-community/releases/download/270102/openwrt-qualcommbe-ipq95xx-linksys_ln6001-squashfs-factory.bin) | Off |
| Community Firmware 261228 / 261230 / 261231 / 270101 | [sysupgrade.bin](https://github.com/ikm-san/ln6001-community/releases/download/270102/openwrt-qualcommbe-ipq95xx-linksys_ln6001-squashfs-sysupgrade.bin) | On |

Read the [installation guide](https://github.com/ikm-san/ln6001-community/blob/270102/patches/files/community/release/INSTALL.md) and verify your download against [SHA256SUMS](https://github.com/ikm-san/ln6001-community/releases/download/270102/SHA256SUMS).

### Backup partition

The LN6001 has two partitions for booting the operating system, A and B.
Updating the firmware while running from partition A writes the update to
partition B. The next update from B overwrites A. See the [recovery guide](https://github.com/ikm-san/ln6001-community/blob/270102/patches/files/community/release/ROLLBACK.md).

### Installation and updates

#### First installation from stock Linksys firmware

1. Confirm that the router is an **LN6001 / MBE70WRT**.
2. Back up your settings if needed, then connect your computer to the router
   using Ethernet.
3. In stock LuCI, open **System → Backup / Flash Firmware**.
4. Select the file ending in `-factory.bin` and clear **Keep settings**.
5. Start the update and keep the router powered on until it finishes rebooting.
6. Renew the computer's DHCP lease and open
   [http://192.168.1.1/](http://192.168.1.1/).
7. Sign in as `root` using the factory administrator password on the bottom label, then
   change the root password.
8. Review the country code, channel, channel width, and transmit power under
   **Network → Wireless**.

The Wi-Fi passphrase on the label can differ from the administrator password.

#### Updating Community Firmware

You can update directly from 261228, 261230, 261231, or 270101 to 270102. In LuCI, open **System → Backup / Flash Firmware**, select the file ending in `-sysupgrade.bin` and leave **Keep settings** checked.

For an existing mesh, unplug LAN1 and LAN3 on the satellite and connect your management computer to LAN2. Update the satellite first. Once it rejoins, update the main router. The pairing is preserved.

Multi-WAN (mwan3) is off by default in 270102. If you use multiple WAN connections, check your policies after updating and enable the service under **System → Startup**.

#### Returning to stock Linksys firmware

On LN6001-JP, use LuCI in 261230 or later to upload the original Linksys 1.2.0.15 `.img` file unchanged. Restoring stock firmware clears Community settings. See the [recovery guide](https://github.com/ikm-san/ln6001-community/blob/270102/patches/files/community/release/ROLLBACK.md).

### Bluetooth mesh pairing (LN6001-JP)

1. Place a freshly installed or factory-reset satellite next to the main router in a private area. Leave LAN4 unplugged on the main router and WAN, LAN1, LAN3 and LAN4 unplugged on the satellite.
2. Within five minutes of the satellite’s first boot, briefly press WPS **once on the main router only**. The satellite joins automatically. Wi-Fi pauses while the settings are applied.
3. Check **Status → Mesh** in LuCI. If the exchange was interrupted, wait for the attempt to end, then briefly press WPS on the main router again. Up to three join attempts share the original five minutes. A normal restart does not reopen the window.

Bluetooth proximity cannot verify device ownership. Pair only one set at a time. Cancellation or competing controllers end discovery.

Add a second or third satellite one at a time. Within five minutes of each satellite’s first boot, select **Add satellite** under **Status → Mesh** on the main router, or hold its WPS button for 3–8 seconds and release it. No action is needed on the satellite.

When **Status → Mesh** shows **Client devices only** for LAN1 and LAN3, use those ports for wired clients. LAN2 is for local management. To use wired backhaul, connect LAN4 on the main router to LAN4 on the first satellite. Connecting LAN1 or LAN3 back to the main network can create a loop.

Depending on channel availability, the MLO link between the main router and satellite can use up to 160 MHz on 5 GHz and 320 MHz on 6 GHz. Open **Status → Mesh** to check the active bands, channel width for each band, and Wi-Fi settings sync status. Automatic width adjustment is off by default.

The mesh supports 802.11k/v/r. Each client decides when to switch access points.

### SQM with CAKE

Open **Network → IPoE SQM presets** on the main router and enter your measured download and upload speeds to preview the suggested rates.

SQM is off by default. On the main router, open **Network → SQM QoS** in LuCI. Check the WAN interface and set download and upload rates in kbit/s slightly below your measured speeds before enabling the queue. Leave SQM off on satellites.

### Projects and filter lists

Thanks to the open-source projects and filter maintainers behind this release.

| Project or filter | Role |
| --- | --- |
| [OpenWrt](https://openwrt.org/) | Firmware platform |
| [LuCI](https://github.com/openwrt/luci) | Web administration interface |
| [Suricata](https://suricata.io/) | IPS/IDS |
| [Emerging Threats Open](https://rules.emergingthreats.net/open/) | Threat detection rules |
| [OpenWrt adblock](https://github.com/openwrt/packages/blob/master/net/adblock/README.md) | DNS-based ad blocking |
| [HaGeZi TIF mini](https://github.com/hagezi/dns-blocklists#tifmini) | Malicious-domain blocklist |
| [WireGuard](https://www.wireguard.com/) | VPN |
| [Tailscale](https://github.com/tailscale/tailscale) | VPN client |

### Notes

- This release is for the **LN6001 / MBE70WRT only**.
- You can install this release through the firmware update menu in LuCI.
  Raw `mtd` writes and forced `sysupgrade` are outside this procedure.

[Source code](https://github.com/ikm-san/ln6001-community) · [Licenses](https://github.com/ikm-san/ln6001-lab/blob/main/LICENSES.md)
