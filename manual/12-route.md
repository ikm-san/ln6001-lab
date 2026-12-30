# 宛先ごとに出口を変える。静的ルートとメトリック

普段は `wan` からインターネットへ出る。拠点内の `10.96.0.0/24` 宛てだけは `wanb` に接続した別のルーターへ渡したい。こんなとき、デフォルトルートの優先順位は変えずに済む。

## 今どちらに出ているか

検証用のOpenWrtルーターには、次の二つの出口を用意した。ここで使うアドレスはすべて閉じた検証網のものだ。

|論理インターフェース|デバイス|次ホップ|デフォルトルートのメトリック|
|---|---|---|---:|
|wan|upl1|10.71.0.1|10|
|wanb|upl2|10.72.0.1|20|

［状態］→［ルーティング］で、経路のターゲット、ゲートウェイ、メトリックとテーブルを確認する。近隣機器の一覧とルーティングテーブルは別の欄にある。

![追加前のアクティブなIPv4ルート。wanとwanbの既定経路が両方ともmainにあり、メトリックは10と20](images/lab-route-before.png)
*画像の出典：仮想環境 · OpenWrt 25.12.7*

ここではmwan3を停止し、同じテーブルの経路で比較した。SSHから `ip route get` を実行すると、指定した宛先にルーター自身が送信するときの経路が分かる。実際の通信は発生しない。

```sh
ip -4 route get 10.96.0.8
ip -4 route get 10.96.1.8
```

## 1行だけ経路を追加する

［ネットワーク］→［ルーティング］でIPv4静的ルートを追加する。インターフェースを `wanb`、ルートタイプを `unicast`、ターゲットを `10.96.0.0/24`、ゲートウェイを `10.72.0.1` にする。詳細設定のメトリックは、違いを見やすくするために `90` とした。

![wanbに経路を追加した画面。ターゲットと次ホップを指定する](images/lab-office.png)
*画像の出典：仮想環境 · OpenWrt 25.12.7*

SSHから同じ内容を設定する場合は次のとおり。LuCIで追加した場合は重ねて実行しない。`office` が未使用で、`uci changes network` に別の変更がないことを先に確認する。作業は変更する経路を通らないLANから行う。

```sh
uci set network.office=route
uci set network.office.interface='wanb'
uci set network.office.target='10.96.0.0/24'
uci set network.office.gateway='10.72.0.1'
uci set network.office.metric='90'
uci changes network
uci commit network
/etc/init.d/network reload
```

## 数字の大きい90が選ばれた理由

![同じテーブルに10.96.0.0/24宛ての経路が加わった。インターフェースはwanb、メトリックは90](images/lab-route-after.png)
*画像の出典：仮想環境 · OpenWrt 25.12.7*

|宛先|追加前|追加後|経路を削除した後|
|---|---|---|---|
|10.96.0.8|upl1|upl2|upl1|
|10.96.1.8|upl1|upl1|upl1|

同一テーブルでは、宛先に一致するプレフィックスが長い経路を優先する。`10.96.0.8` に対しては `/24` が `/0` より具体的だ。メトリックの小さいデフォルトルートが優先されるのは、同じ `/0` 同士を比べたときだ。

今回追加した経路だけを消すには、LuCIで該当行を削除して適用する。SSHなら `uci delete network.office`、`uci commit network`、`/etc/init.d/network reload` の順に実行する。

## 経路が正しくても届かなければ

`ip route get` で確認したのは送信経路までだ。LANの端末から使うなら、[ゾーン間の転送許可](16-firewall.md)と、相手側から送信元へ戻る経路も確認する。NATを使っている場合は、相手から見える送信元が変わる。

[mwan3](23-mwan.md)やVPNで経路を制御している場合は `ip -4 rule show` も読む。パケットに付いたマークや送信元によって、参照するテーブル自体が異なる場合がある。

[ip-routeのgetとshowの違い](https://man7.org/linux/man-pages/man8/ip-route.8.html)

<!-- manual:nav -->

---

[前章　IPv6の経路、PD、RA、DHCPv6](11-ipv6.md)　・　[目次](README.md)　・　[次章　UCIの保存・適用・取り消し](13-uci.md)
