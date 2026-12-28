# Linksys Velop WRT Pro 7 LN6001 Community Firmware

## 日本語

Linksys Velop WRT Pro 7 (LN6001 / MBE70WRT) 向けの最新のコミュニティーファームウェアです。

[Suricata](https://suricata.io/)と[Emerging Threats Open](https://rules.emergingthreats.net/open/)を活用したネットワーク保護機能に対応。IoT機器やホームネットワーク向けに選定した検知ルールで、既知のマルウェア通信やボットネット活動、ネットワーク機器を狙う攻撃を検知します。機能を有効にすると、選定した高確度の検知ルールに基づいて不正な通信を自動遮断。不審な通信や遮断イベントは、ルーターの管理画面で確認できます。また、[Threat Intelligence Feeds (TIF) DNS Blocklist - mini version](https://github.com/hagezi/dns-blocklists#tifmini)を活用したWEBフィルタリングにてフィッシング詐欺、マルウェア、スパイウェアなどの悪意のあるドメインなどを自動的に遮断します。有料の脅威情報サブスクリプションは不要です。 ※IPS/IDS及びWebフィルタリング機能はインターネット設定実施後に有効化してください。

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
| バージョン | [261228](https://github.com/ikm-san/ln6001-community/releases/tag/261228) |
| 対応モデル | Linksys LN6001 / MBE70WRT |
| OpenWrt | `SNAPSHOT dad8b7a101` |
| Linux カーネル | `6.18.68` |
| Auto-IPoE | `26.12.28` |

### ダウンロード

[ファームウェアをダウンロード](https://github.com/ikm-san/ln6001-community/releases/download/261228/openwrt-qualcommbe-ipq95xx-linksys_ln6001-squashfs-factory.bin)。
インストール前に [SHA256SUMS](https://github.com/ikm-san/ln6001-community/releases/download/261228/SHA256SUMS) でダウンロードしたファイルを確認してください。

### バックアップパーティションについて

LN6001 には、OS 起動用のパーティションが 2 つあります。A 側からファームウェアを更新すると B 側に書き込まれ、次に B 側から更新すると A 側が上書きされます。[復旧手順](https://github.com/ikm-san/ln6001-community/blob/261228/patches/files/community/release/ROLLBACK.md)

### インストール・アップデート

#### Linksys 純正ファームウェアからの初回インストール

1. ルーターが **LN6001 / MBE70WRT** であることを確認します。
2. 設定のバックアップが必要な場合は保存し、ルーターに PC を Ethernet で接続します。
3. Linksys 純正の LuCI で **システム → バックアップ / ファームウェア更新** を開きます。
4. ファイル名の末尾が `-factory.bin` のファイルを選択し、**設定を保持する（Keep settings）** のチェックを外します。
5. 更新を開始し、再起動が完了するまで電源を切らずに待ちます。
6. PC の DHCP リースを更新し、[http://192.168.1.1/](http://192.168.1.1/) を開きます。
7. CPE 底面ラベルに記載されたパスフレーズを使って root としてログインし、
   root パスワードを変更します。
8. **ネットワーク → 無線**で国コード、チャンネル、帯域幅、送信出力を確認します。

Wi-Fi のパスフレーズも CPE 底面のラベルに記載されています。

#### Community Firmware からのアップデート

261228 が最初のバージョンです。次回のリリースからは、LuCI の同じ画面で新しいバージョンの `-sysupgrade.bin` を選び、**設定を保持する（Keep settings）** にチェックを入れたまま更新できます。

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

This is the latest Community Firmware for the Linksys Velop WRT Pro 7
(LN6001 / MBE70WRT) OpenWrt router.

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
| Version | [261228](https://github.com/ikm-san/ln6001-community/releases/tag/261228) |
| Supported models | Linksys LN6001 / MBE70WRT |
| OpenWrt | `SNAPSHOT dad8b7a101` |
| Linux kernel | `6.18.68` |
| Auto-IPoE | `26.12.28` |

### Download

[Download the firmware](https://github.com/ikm-san/ln6001-community/releases/download/261228/openwrt-qualcommbe-ipq95xx-linksys_ln6001-squashfs-factory.bin).
Before installation, verify your download against [SHA256SUMS](https://github.com/ikm-san/ln6001-community/releases/download/261228/SHA256SUMS).

### Backup partition

The LN6001 has two partitions for booting the operating system, A and B.
Updating the firmware while running from partition A writes the update to
partition B. The next update from B overwrites A. See the [recovery guide](https://github.com/ikm-san/ln6001-community/blob/261228/patches/files/community/release/ROLLBACK.md).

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
7. Sign in as root using the passphrase printed on the CPE's bottom label, then
   change the root password.
8. Review the country code, channel, channel width, and transmit power under
   **Network → Wireless**.

The Wi-Fi passphrase is also printed on the CPE's bottom label.

#### Updating Community Firmware

261228 is the first release. Starting with the next release, use the same page in LuCI to select the new version’s `-sysupgrade.bin` file and leave **Keep settings** checked.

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
