# MacからOpenWrtルーターにSSH公開鍵でログインする

SSHで初めて接続したときに表示される「ホスト鍵」と、LuCIの［SSH キー］に登録する「公開鍵」は、確認する相手が違う。

|使う側|確かめたいこと|確認に使う鍵|
|---|---|---|
|Mac|接続先がいつものOpenWrtルーターか|ルーターのホスト鍵|
|OpenWrtルーター|登録した人がログインしようとしているか|Mac側で管理している秘密鍵に対応する公開鍵|

管理用LANから作業する。外部からのSSH接続やポート転送を追加する必要はない。ここでは管理アドレスを `192.168.1.1`、SSHのポートを `22` とする。

## 先に接続先を確認する

［システム］→［管理］→［SSH アクセス］で、SSHサービスが有効か、どのポートで待ち受けているかを見る。管理用LANにMacを有線でつなぎ、[普段のSSH接続](03-system.md)を一つ残しておく。LuCIも開いたままにする。

![LN6001のSSHアクセス。インターフェース、ポート、パスワード認証を別々に確認する](images/r5-ssh.png)
*画像の出典：LN6001 実機 · コミュニティ版 261230*

初回接続では、信頼できる管理経路で確認したホスト鍵の指紋と照合する。別の機器を同じアドレスにつないだ場合や、ファームウェアの初回導入後に、前回と違う鍵が表示されることがある。警告が出たら、対象の機器と鍵が変わった理由を確認する。警告を消すために登録済みのホスト鍵を一括削除しない。

## Macでルーター用の鍵を用意する

既存の管理用の鍵を使う場合は、次の作成作業を省ける。新しく作る場合は、Macのターミナルでファイル名が空いていることを確認する。

```sh
key="$HOME/.ssh/ln6001_admin"
if [ -e "$key" ] || [ -e "$key.pub" ]; then
    echo '同じ名前のファイルがあるので作成を中止しました'
else
    mkdir -p "$HOME/.ssh" &&
    ssh-keygen -t ed25519 -f "$key" -C 'macbook-router'
fi
```

秘密鍵を保護するパスフレーズを設定する。`ln6001_admin` が秘密鍵、`ln6001_admin.pub` が公開鍵だ。LuCIへ渡すのは、名前の末尾に `.pub` が付いたファイルの内容だけ。

```sh
ssh-keygen -lf "$HOME/.ssh/ln6001_admin.pub"
pbcopy < "$HOME/.ssh/ln6001_admin.pub"
```

1行目はMac側の公開鍵の指紋を表示する。最初に接続するときのルーターのホスト鍵の指紋とは一致しない。2行目で公開鍵をクリップボードにコピーする。

## LuCIで公開鍵を登録する

［システム］→［管理］→［SSH キー］を選ぶ。入力欄に貼り付けて［公開鍵を追加］を押す。登録した鍵の種類とコメント、公開鍵の表示を確認する。LuCIでは公開鍵のデータが長いと途中が省略される。この表示は `ssh-keygen -lf` が出す指紋とは形式が違う。ほかの管理者の鍵はそのまま残す。

![［SSH キー］の画面。Macでコピーした公開鍵を下の欄に貼り付ける](images/r5-ssh-key.png)
*画像の出典：LN6001 実機 · コミュニティ版 261230*

## 新しい接続で試す

別のターミナルを開く。管理用LANから直結している例なので、接続先の別名や踏み台など、MacのSSH設定にある指定は使わない。ホスト鍵の確認は通常どおり行う。実際の管理アドレスとポートに合わせて実行する。

```sh
key="$HOME/.ssh/ln6001_admin"
if [ -f "$key" ] && [ -f "$key.pub" ]; then
    ssh-keygen -lf "$key.pub"
    ssh -v -F /dev/null -o IdentityAgent=none \
        -o IdentitiesOnly=yes -o PreferredAuthentications=publickey \
        -i "$key" -p 22 root@192.168.1.1 'id -u'
else
    echo '指定した鍵ファイルを確認してください' >&2
fi
```

`-F /dev/null` で設定ファイルに登録した別の鍵が追加されるのを防ぎ、`IdentityAgent=none` でSSHエージェントを使わずに試す。秘密鍵を開くためにMac側のパスフレーズを尋ねられることがある。

`Server accepts key` に出た指紋が直前の `ssh-keygen -lf` の表示と一致し、公開鍵認証が成功したことを確認する。最後の `0` はリモートで実行した `id -u` の結果で、接続ユーザーがrootであることを示す。使用した鍵を特定するにはこの数字だけでは足りない。`-v` の出力には端末の情報やアドレスが含まれるので、そのまま共有しない。

|症状|確認する場所|
|---|---|
|接続がタイムアウトする|管理アドレス、接続中のLAN、ファイアウォールの受信設定|
|Connection refused|Dropbearが起動しているか、指定したポートで待ち受けているか|
|Permission denied (publickey)|Macで指定した鍵とLuCIに登録した公開鍵の組み合わせ、接続ユーザー|
|ホスト鍵の変更警告|接続先の機器、初回導入などで鍵が変わった経緯|

パスワード認証の設定はこの手順では変更していない。使わなくなったMacの鍵を削除する場合も、残す鍵で別の接続が成功してから該当する公開鍵だけを削除する。

[LuCIの公開鍵の表示処理](https://github.com/openwrt/luci/blob/openwrt-25.12/modules/luci-mod-system/htdocs/luci-static/resources/view/system/sshkeys.js)　[OpenSSHのssh-keygen](https://man.openbsd.org/ssh-keygen)　[SSHクライアントの接続オプション](https://man.openbsd.org/ssh_config)　[OpenWrtのDropbear起動設定](https://github.com/openwrt/openwrt/blob/v25.12.7/package/network/services/dropbear/files/dropbear.init)

<!-- manual:nav -->

---

[前章　大きな転送だけ止まるときのMTU](40-mtu.md)　・　[目次](README.md)　・　[次章　ARPとFDBから接続ポートを調べる](42-neigh.md)
