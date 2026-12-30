# LN6001のOpenWrtを自分でビルドする手順と、更新ファイルの選び方

公開された機能を使いたい場合は、[ビルド済みのコミュニティファームウェア](https://github.com/ikm-san/ln6001-lab)を入手できます。LuCIの表示を変えたり、自作の機能を組み込んだりする場合は、[ソースコード](https://github.com/ikm-san/ln6001-community)からビルドします。

対象はLinksys Velop WRT Pro 7（LN6001）用の最新のOpenWrtコミュニティファームウェアです。以下ではOpenWrt 25.x以降の手順を扱い、コマンドは[本家OpenWrtのSNAPSHOTをベースにした配布タグ `261230`](https://github.com/ikm-san/ln6001-community/blob/261230/README.md)を例にします。別の版を利用する場合は、そのタグのREADMEと必要なパッケージをそろえてください。

## 1　Linuxの作業場所を用意する

大文字と小文字を区別するファイルシステム上で、一般ユーザーとして作業します。WSLではWindowsのドライブをマウントした場所を避け、Linux側のホームディレクトリを使います。作業中のシェルでは `PATH` の各項目もLinux側の絶対パスに絞ります。空白を含むWindowsのパスが混ざると、イメージを生成する最後の工程で失敗することがあります。

[OpenWrtのビルドに必要なツール](https://github.com/openwrt/openwrt/blob/v25.12.7/include/prereq-build.mk)に加え、Git、Python 3.11以降、curlを用意します。構成と検査に使うNode.jsや追加ツールは[ビルドガイド](https://github.com/ikm-san/ln6001-community/blob/261230/patches/files/community/README.md)で確認してください。

## 2　ビルド用のソースを生成する

```sh
git clone --depth 1 --branch 261230 https://github.com/ikm-san/ln6001-community.git
cd ln6001-community
./patches/prepare --check
./patches/prepare
cd .local/openwrt
```

最初の `--check` は配布元のファイルから一時的にツリーを生成して照合します。手を加える前に実行してください。次のコマンドで作業用のツリーを作ります。以降は `.local/openwrt` の中で作業します。あとから元の `patches/files` を編集しても、このツリーには反映されません。

![ソース取得後に生成する場所と、追加パッケージの位置](images/build.png)
*画像の出典：構成図*

## 3　追加パッケージと構成をそろえる

Suricata IPSを含む構成なら次の順に実行します。

```sh
./community/download-apks
./community/check-apks
./community/configure
python3 -B community/test-inputs.py
node community/test-segments.js
```

開発用にSuricata IPSを省く場合は、最初の3コマンドのそれぞれに `--development` を付けます。`configure` は `.config` を作り直します。残したい編集がある場合は、先に差分を保存してください。

## 4　ビルドして生成物を確認する

```sh
make -j4 world
python3 -B community/verify.py
python3 -B community/verify-images.py
ls bin/targets/qualcommbe/ipq95xx/
```

並列数は環境に合わせて調整します。途中でエラーになった場合は、以前生成したファイルが残っていても書き込まないでください。ファイル名とハッシュの確認に加え、変更した機能ごとのテストが必要です。

## 5　コミュニティ版から更新する

LN6001用の `-sysupgrade.bin` を選びます。自作したイメージと配布版は中身が変わるため、配布版のSHA-256を自作イメージの照合には使えません。自分のビルドが出力したチェックサムと比較してください。

管理用の有線LANから設定をバックアップします。変更内容と対象のリリースノートで、設定を引き継げるか確認してください。初めて導入する場合のファイルと操作は[導入手順](https://ikm-san.github.io/ln6001-lab/firmware.html)を参照してください。

［システム］→［バックアップ/フラッシュ］の［イメージファイルをフラッシュ］からファイルを選びます。機種やイメージの検査で互換性の警告が出たら、強制せずに中止します。

![［バックアップ/フラッシュ］。上段で設定をバックアップし、下段でファームウェアを選択する](images/r5-flash.png)
*画像の出典：LN6001 実機 · コミュニティ版 261230*

コミュニティ版からコミュニティ版への更新で、設定を引き継げる組み合わせなら、設定の保持をオンにします。強制書き込みは選びません。互換性や引き継ぎの条件が分からない場合は、書き込み前に中止してください。

書き込みから再起動が終わるまで、電源を切らずに待ちます。再びLuCIにログインして、ファームウェアの情報、インターネット接続、追加した機能を確認します。複数回線を使う場合は、[mwan3の起動状態と設定](23-mwan.md)も確認してください。

## エラーが出たとき

|症状|確認箇所|
|---|---|
|`Keeping existing`|生成先がすでにある。続きの作業ならそのディレクトリを使う|
|`OpenWrt base differs`|取得したソースに編集したファイルや追加ファイルが混ざっていないか|
|`Unexpected hidden input`|エラーが指すディレクトリで `ls -A` を実行し、隠しファイルを確認|
|ビルド後に変更が反映されない|`make` を実行した場所、`configure` の実行順、実際に選んだイメージを確認|

[配布元の検査結果と検査範囲](https://github.com/ikm-san/ln6001-community/blob/261230/patches/files/community/QUALIFICATION.md)

<!-- manual:nav -->

---

[前章　MacのAIからカメラ用Wi-Fiを設定](28-ai.md)　・　[目次](README.md)　・　[次章　ログと起動状態を時刻から追う](30-logs.md)
