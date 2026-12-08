# 進み具合

新しいものを上に足す。

## 2026-12-08 ログインの指紋認証が OFF になった

- オーナーが `bin/install-etc.zsh install` を実行して再起動（20:40）。GDM の指紋の表示は消え、パスワードでログインできている（オーナーが確かめた）
- `status` は3つとも same。`/etc/pam.d/system-auth` に指紋の行は無く、元のファイルは `system-auth.bak-20261208203953` に控えてある

## 2026-12-08 再起動後も GDM に指紋の表示が出た原因（入れていなかった）

オーナーから：再起動（20:31）したら、GDM のログイン画面にまだ指紋の表示が出た。
- `bin/install-etc.zsh install` はまだ実行されていなかった：`status` は3つとも differs、`/etc/pam.d/system-auth` には指紋の行が残っている（日付も元のまま）、`.bak-日時` は無い。`/etc/dconf/db/gdm.d` も `/etc/dconf/profile/gdm` も無く、dconf の db は ibus だけ
- 指紋の表示の出どころ：今回も GDM のパスワードの経路（`gdm-password`）からログインしていて（パスワードでキーリングも開いた）、それが始まったのと同時に fprintd が起動していた。`gdm-password` が読む `system-auth` の指紋の行が、指紋を聞いている。もう一つ、GDM の `enable-fingerprint-authentication` が元のまま true で、指紋が登録されているので、GDM は指紋専用の経路（`/usr/lib/pam.d/gdm-fingerprint`）も使える。用意した3つのファイルで両方とも止まる
- リポジトリは直していない（足りないものは無い）。オーナーが `~/ghq/github.com/yuyagishita/dotfiles/bin/install-etc.zsh install` を実行し（ファイルごとに y で答える。最後に `dconf update` も走る）、ログアウトして GDM を確かめる
- 登録した指紋は消していない

## 2026-12-08 push（dotfiles・dotfiles-private）

オーナーが push を許可（force push はしない）。
- dotfiles：`git fetch` で origin は先に進んでいなかった（ローカルが 9 コミット先）。push する前に差分を grep し、秘密の値が無いのを確かめた。`203e61e..1da0b0d` を push
- dotfiles-private：`gh repo view` で visibility が PRIVATE なのを確かめ、`f84eff2..3610712` を push
- `.gitconfig` のコミットしていない変更（gh の credential helper）はそのまま残した
- この記録のコミットも、続けて push する

## 2026-12-08 OBS は録画中だけ画面を消さない（(a)）

オーナーの判断：(a) にする。OBS は録画しているあいだだけ画面を消さず、開いているだけなら消す。(b)（ブラウザの動画でも消す）はしない。
- `hyprland.lua` の `obs-recording` ルールから `idle_inhibit = "always"` を外した（OBS を ws5 に開くのはそのまま）
- `dpms-off-unless-fullscreen.sh`：「OBS が開いている」の代わりに「OBS が録画中」なら消さない。見分け方：OBS かその子プロセスが動画ファイル（mkv・mp4 など）を書き込み用に開いているか、を /proc で見る。OBS の録画（今の設定は Simple・mkv・`~/yagira/raw`）は子プロセス `obs-ffmpeg-mux` がファイルに書く。websocket（yagira の .env のパスワードが要る）や `obsctl status`（uv run で起動し、出力は人向けの文）より、依存が無く速いのでこちらにした。全画面・ws9 が見えているときに消さないのはそのまま
- 試したこと：画面を消す行を echo にした写しと、bash の写しを `obs` という名前で動かした偽の OBS で確かめた。OBS なし → 消す、開いているだけ → 消す、子が mkv に書き込み中 → 消さない、子が mkv を読むだけ → 消す、本体が mkv に追記中 → 消さない
- `hyprctl reload` は ok、`configerrors` は空。OBS は起動していなかったので起動していない
- 本物の OBS で録画中に 10 分さわらず、消えないかはまだ見ていない。録画が子プロセスの書き込みとして見えるかも、本物では未確認（次に録画するとき）
- コミットはローカルだけ。push していない

## 2026-12-08 画面が暗くならなかった原因（直していない）

オーナーから：さっきアイドルで画面が暗くならなかった。全画面の ws があった？
- アイドルの仕組み：hypridle 0.1.8 が 10 分で `dpms-off-unless-fullscreen.sh` を呼ぶだけ（暗くする段階は無く、画面を消す）。スクリプトは、見えている ws の全画面の窓・ws9 が見えている・OBS が開いている、のどれかなら消さない
- 調べた時点（20:23）：全画面の窓は無かった。Hyprland の `inhibitingIdle` はどの窓も false
- 原因（いちばん考えられるもの）：OBS が 19:53〜20:21 に開いていた（portal のログで確かめた。20:20 に一度起動し直している）。OBS には `obs-recording` ルールの `idle_inhibit = "always"` があり、開いているあいだ hypridle は発火しない。発火してもスクリプトが OBS を見て消さない。12/7 に入れた、つもりどおりの動き
- もう一つ：Firefox が ws1（DP-2 に見えている）で Twitch の配信を再生していた（音が出ている、Corked: no）。ブラウザは動画の再生中、D-Bus の `org.freedesktop.ScreenSaver` に Inhibit を出し、それを受け取るのは hypridle（名前の持ち主）。hypridle の出力は /dev/null なので、実際に Inhibit が来ていたかはログでは確かめられなかった。hypridle を起動し直すと Firefox の Inhibit が消えて確かめられなくなるので、起動し直していない
- 全画面は原因ではなさそう。OBS が開いていればそれだけで消えないので、全画面があったかどうかで結果は変わらない
- 直していない：どちらもつもりどおりの動きなので。変えるなら案は2つ。(a) OBS は録画中だけ消さない（開いているだけなら消す）、(b) ブラウザの動画でも消す（hypridle の `ignore_dbus_inhibit = true`。動画を見ているときも消えるようになる）。オーナーの判断待ち

## 2026-12-08 ログインの指紋認証を OFF にする（入れるのはオーナー）

オーナーの指示：ログインのときの指紋認証を OFF にし、パスワードのログインはそのまま使えるようにする。
- 調べたこと：ログイン画面は GDM（今のセッションは `gdm-password` から）。`gdm-password` は `system-local-login` を経て `/etc/pam.d/system-auth` を読み、そこに pambase の元には無い指紋の行が足されていた（細かいことは SECURITY.local.md）。GDM 自身の指紋の設定（`org.gnome.login-screen enable-fingerprint-authentication`）も、元のまま true。登録済みの指紋は消していない
- 直し方：`etc/pam.d/system-auth` に pambase 20260616-1 の元のファイルを置いた（今のファイルとの違いは指紋の2行だけ。`pam_unix` のパスワードはそのまま）。GDM には `etc/dconf/profile/gdm`（`system-db:gdm` を足す）と `etc/dconf/db/gdm.d/00-no-fingerprint` を置いた
- 入れ方：`bin/install-etc.zsh` を足した。PAM の設定はユーザーが書き換えられるとまずいので、シンボリックリンクにせず root のファイルとしてコピーする。`status` は違いを出すだけ。`install` は1つずつ diff を出して聞き、元のファイルを `.bak-日時` に控えてから入れ、dconf を変えたら `dconf update` する。Mac では動かない。CLAUDE.md の一覧に足した
- sudo が要るので、/etc にはまだ入れていない。`status` では3つとも「differs」。オーナーが実行する
- 入れたあとの確認（未）：GDM でパスワードでログインできること、指紋を聞かれないこと
- コミットはローカルだけ。push していない

## 2026-12-08 ws9 の Chromium をログインのときではなく OBS の起動のときに開く

オーナーの指示：ws9 に Chromium を開くのを、OBS を起動したときにする。
- OBS の起動のしかた：ランチャー（`com.obsproject.Studio.desktop`、`Exec=obs`）と yagira の `tools/ytready`（`hl.dsp.exec_cmd("[workspace 5 silent] obs")`）。どちらも Hyprland の子として起動する（今の OBS も親は Hyprland）。`obsctl` は OBS を起動しない
- やり方：ラッパーや .desktop の上書きでは片方しか拾えない。そこで `hyprland.lua` で `hl.on("window.open")` を使うことにした（Hyprland 0.57.2 のソースでイベント名を確かめた）。OBS の窓（`com.obsproject.Studio`／`obs`）が開いたとき、ws9 の窓が 0 なら Chromium を `workspace = "9 silent"` で開く。OBS は窓を何枚か開くことがあるので、15 秒は2度目を開かない
- Chromium は別のプロフィール（`--user-data-dir=$HOME/.local/state/chromium-ws9`、`--no-first-run --no-default-browser-check --password-store=basic`）で開く。理由：いつもの Chromium が起動していると、新しい窓は exec の workspace の指定（Hyprland は PID で見る）が効かず、今の ws に開いてフォーカスも取る。実際に試して ws1 に開いたので、その窓は閉じてフォーカスを firefox に戻した
- 試し方：今の OBS は止められないので、一時的に条件をテスト用の窓（`wezterm --class ws9probe`、ws18 に silent）と ws19 に書き換えて reload した。空の ws19 → 別の PID の Chromium が ws19 に開いた（いつもの Chromium は起動中）。ws19 に窓があるとき → 開かなかった。テスト用の窓と Chromium は閉じ、設定を元に戻した
- ログインのときの `hl.exec_cmd("chromium", { workspace = "9 silent" })` は外した。`hyprctl reload` は ok、`configerrors` は空。ws9 には前に開いた Chromium（いつものプロフィール）がそのまま残っている
- 本物の OBS の起動で開くかは、まだ見ていない（次に OBS を起動したとき。ws9 が空のときだけ開く）
- ytready は ws9 に映すページを開くとき、自分で開いたのではない窓を別の ws に寄せる。なので、ここで開いた Chromium もそのとき寄せられる（閉じられはしない）
- コミットはローカルだけ。push していない

## 2026-12-08 ログインしたとき ws9 に Chrome を開く

オーナーの指示：再起動のあと ws9 が空で、OBS が ws9 を映しているか確かめられなかったので、ログインしたとき ws9 に Chrome を開く。
- 入っているのは Chromium だけ（`/usr/bin/chromium`。`google-chrome` は無い）
- `hyprland.lua` の `hyprland.start` に `hl.exec_cmd("chromium", { workspace = "9 silent" })` を足した（Lua 設定での exec-once ＋ `[workspace 9 silent]`。firefox の行と同じ書き方）。hypr の設定は Linux だけなので Mac には影響しない
- `hyprctl reload` は ok、`configerrors` は空
- 今のセッションでは `hyprctl dispatch 'hl.dsp.exec_cmd("chromium", { workspace = "9 silent" })'` で開いた。Chromium は ws9 に開き、フォーカスは ws1（firefox）のまま。ほかの窓は動いていない
- 次にログインしたときに ws9 に開くか、OBS が ws9 の Chromium を映しているかは、まだ見ていない
- コミットはローカルだけ。push していない

## 2026-12-08 PC の再起動のあとの確認（ws9・xdph のログ）

オーナーが PC を再起動した（19:51 起動）。窓は動かしていない。
- ws9：再起動直後から、窓が無くても DP-2 にある。`hyprctl workspacerules` で 9: DP-2・persistent: true
- xdph のログ：起動ログも、OBS の起動（19:53:44）のときのやりとりも、その時刻で `journalctl --user -u xdg-desktop-portal-hyprland` に出た（override の stdbuf が効いている）
- OBS の取り込み：`restore data valid, not prompting` → `SHAREDATA returned selection 3`（xdph v1.5.0 のソースで 3 = TYPE_WORKSPACE）→ `Sharing initialized`、新しい token を送った。ピッカーは通っていない。ログには workspace 名が出ないので、permission store（`screencast`）を見た：workspace を持つ token は 3 つともすべて `'9'`（残り 1 つは SnekStudio のウィンドウ）→ ws9 に戻した
- 取り込んだ中身が映っているか（OBS の画面）は見ていない
- コミットはローカルだけ。push していない

## 2026-12-08 xdph のログをその場で journal に出す

依頼（yagira の調べから）：xdg-desktop-portal-hyprland のログがまとめてしか書かれず、OBS が起動し直したあとの肝心な所の手前で切れるので、その場で書かれるようにする。
- 原因：xdph v1.5.0 のソース（`src/helpers/Log.hpp`）はログを `std::cout << ... << "\n"` で書き、flush しない。journal（パイプ）宛てでは stdout がブロック単位のバッファになる。今までの journal も、たくさんの行が同じ時刻にまとめて入っていた
- `.config/systemd/user/xdg-desktop-portal-hyprland.service.d/override.conf` を足し、`setup.zsh`（Linux のみ）でリンクする。中身は `ExecStart=` を空にしてから `ExecStart=/usr/bin/stdbuf -oL /usr/lib/xdg-desktop-portal-hyprland`（Type=dbus は ExecStart が1つだけなので空にする必要がある。systemd.service(5) で確認）。journal の名前が `stdbuf` になったので `SyslogIdentifier=xdg-desktop-portal-hyprland` も入れた
- `systemctl --user cat` で override が読まれていること、動いている portal に `LD_PRELOAD=libstdbuf.so`・`_STDBUF_O=L` が付いていることを確かめた。再起動直後の起動ログが、その時刻（ミリ秒ちがい）で `journalctl --user -u xdg-desktop-portal-hyprland` に出た
- OBS は起動中だった。websocket の `GetRecordStatus` で録画していないことを確かめてから portal を2回再起動した。録画は始めていない。再起動後も OBS の『画面（workspace 9）』は `videoActive: true` と返すが、中身が映り続けているかは見ていない。おかしければ OBS を起動し直す
- OBS を起動し直したときのログ（workspace を返すところ）は、まだ見ていない
- コミットはローカルだけ。push していない

## 2026-12-08 画面共有の選択画面を出さずに ws9 を返す

オーナーの指示（Chief of Staff 経由）：OBS の画面の取り込みは、選択画面を出さずに最初から自動にしてよい。
- `.config/hypr/scripts/share-picker-ws9.sh` を足し、`xdph.conf` の `custom_picker_binary` に指定した。出力は `[SELECTION]r/workspace:9`（`r` = restore token を許可）。書き方は xdph v1.5.0 のソース（`src/shared/ScreencopyShared.cpp` の `parsePickerSelection`）で確かめた。ws9 が候補に無いときだけ、今までどおり `hyprland-share-picker` に任せる
- 頼んできたアプリは見分けられない：xdph はピッカーにアプリの情報を渡さない（環境変数は WAYLAND_DISPLAY・各共有リストなどだけ）。portal が受け取る appid も、OBS のようにホストで動くアプリは空（journal で確かめた）。なので、どのアプリが頼んでも ws9 を返す（オーナー了承済み）。restore token が無い・使えない他のソース（OBS の SnekStudio のウィンドウ取り込みなど）やブラウザの画面共有も ws9 になる
- portal は PATH が `/usr/local/bin:/usr/bin` だけで、シェルを通さずに起動するので `~` は展開されない。そのためパスはホームからの絶対パスで書いた
- 録画中でないこと（websocket の `GetRecordStatus`）を確かめてから OBS を止め、portal を再起動した。OBS は残っていた restore token で ws9 を取り込み直し、ピッカーを通らなかった。そこで OBS を止めて、シーンのファイル（`Untitled.json`）の『画面（workspace 9）』の `RestoreToken` だけを消してから起動し直した（元のファイルは作業用の一時ディレクトリに控えた）。選択画面は出ず、19 ms で source selected になり、新しい token が保存された
- websocket の `GetSourceScreenshot` は 3840x2160 で、真っ白ではなかった（標準偏差 0.24）。DP-2 には ws1 が出ているのに ws9 の中身が写っているので、モニタ全体ではなく ws9 そのものを取り込んでいる。録画は始めていない
- コミットはローカルだけ。push していない

## 2026-12-08 ws9 を空でも残す・画面の選択を覚えさせる

依頼：撮影用 ws9 の取り込みの設定を毎回やらずに済むようにする。
- ws9 のルールに `persistent = true` を足した。reload ok・`configerrors` 空。`hyprctl workspacerules` で 9: DP-2・persistent: true
- `.config/hypr/xdph.conf` を足した（`screencopy { allow_token_by_default = true }`）。書き方は wiki（hypr-ecosystem/user/xdg-desktop-portal-hyprland）で確かめ、xdph 1.5.0 のバイナリにもこのキーがある。`~/.config/hypr` はディレクトリごとリンクなので setup.zsh の変更は不要
- OBS が起動中なので portal は再起動していない。効くのは portal の次の起動（再ログインなど）から。そのあと OBS で一度画面を選び直し、「Allow restore token」にチェックが入った状態で許可すると、次からは選択画面が出なくなるはず（未確認）
- コミットはローカルだけ。push していない

## 2026-12-08 push と履歴から会社のパスを消す（force push）

オーナーが push・force push を許可（Discord 経由）。
- コメントのアプリ名を一般的な言い方に直した（`CLAUDE.md` と `hyprland.lua` のコメントだけ。ルールは触っていない。reload ok・`configerrors` 空）。ホームのパスとメールはそのまま
- 履歴の書き換え：会社名は `.gitconfig`（includeIf のパス）と `macos/.zshrc`（会社の org の PATH とコメント）の 2 ファイルに入っていた。git-filter-repo が入っていないので `git filter-branch --index-filter` で、この 2 ファイルの会社名を `work` に置き換えた（main の 196 コミット）。今の作業ツリーの中身は変わらない（HEAD の tree が書き換え前と同じ）
- コミットしていない `.gitconfig` の gh credential の変更は stash で守り、終わってから戻した
- `--force-with-lease` で push：`e95b907...f84e69d`。この節より前に書いたコミットのハッシュは、書き換えで全部変わっている
- GitHub から clone し直して、全履歴に会社名が 0 件なのを確かめた。ただし古いコミット（`b053b68` など）は、ハッシュを直接指定すると GitHub の API でまだ見られる。完全に消すには GitHub サポートへの依頼が要る
- Mac の clone は、作業を退避してから `git fetch && git reset --hard origin/main` が要る（オーナーに伝える）

## 2026-12-08 ws9 を外部モニタに固定・push と履歴の書き換えの前の確認

- ws9 を外部モニタ（`outputPrimary` = DP-2）に固定した（`c191ae7`、ローカル）。reload は ok、`configerrors` は空。`hyprctl workspacerules` で 9→DP-2、5→eDP-1 のまま、今の ws9 は DP-2 にある
- 未 push の 4 コミット（`68709ae`〜`c191ae7`）のメッセージと差分を grep：活動が分かる語・会社名・メール・個人のパスは無し。「撮影用」「OBS」だけ（一般的な書き方として許されている範囲）
- 今の追跡ファイルを grep：前から公開済みのものが見つかった。個人のパス（Linux のホームのフルパス：`.zprofile`・`.zshrc`・`bin/backup-obsidian.sh`・`.config/hyprpanel/config.json`、Mac のホームのフルパス：`macos/.zprofile`・nvim の 2 ファイル・`.gitconfig` のコメント）、`.gitconfig` の `[user] email`（個人の gmail。全コミットの作者欄にも入っている）、アプリの名前（`CLAUDE.md`・`hyprland.lua` のコメント）。直すと動きが変わるもの・範囲が広いものがあるので、まだ直していない
- force push の影響：PUBLIC、fork 0、開いている PR 0、タグ無し、ブランチは main だけ。ただし Mac にも clone がありそう（このリポジトリは Mac でも使う）
- push も force push もまだしていない。オーナーの確認待ち

## 2026-12-07 ワークスペース5（OBS）を内蔵ディスプレイに固定

依頼：OBS はいつも ThinkPad 本体の画面に出す。
- 内蔵ディスプレイは `eDP-1`（`outputSecondary`）、外部は `DP-2`（LG 4K）。OBS の window rule で monitor を指定するより、workspace のルールで5を固定する方が確実（OBS は5に開くので、5がどこにあっても内蔵側）なので、`hl.workspace_rule({ workspace = "5", monitor = outputSecondary })` を足した。1・2 のルールは変えていない
- 起動中の OBS は5ごと DP-2 → eDP-1 に移した：`hl.dsp.workspace.move({ workspace = 5, monitor = "eDP-1" })`。前後でフォーカス（firefox）と各モニタに出ているワークスペース（DP-2=1、eDP-1=2）は変わらなかった。OBS は `inhibitingIdle: true` のまま
- ワークスペース9はルールがなく、今は存在しない（空）。Super+9 を押したとき、フォーカスのあるモニタに作られる
- `hyprctl reload` は ok、`configerrors` は空。外部モニタを外した状態・つなぎ直した状態ではまだ確かめていない
- コミットはローカルだけで、push していない

## 2026-12-07 OBS はワークスペース5に開く（撮影用の9から外す）

直し：ワークスペース9は OBS の画面キャプチャが映す画面（Chromium で資料を出す）なので、OBS 自体が9にあると自分を映してしまう。
- window rule を `obs-recording` に改名し、OBS を `workspace = "5"` に開くようにした。`idle_inhibit = "always"` はそのまま
- `dpms-off-unless-fullscreen.sh`（ws9 が見えている・OBS があるときは消さない）は変えていない
- 起動中の OBS を 9→5 へ、フォーカスを動かさずに戻した。`inhibitingIdle: true` のまま
- `hyprctl reload` は ok、`configerrors` は空。新しく起動した OBS が5に開くかは、まだ確かめていない
- コミットはローカルだけで、push していない

## 2026-12-07 ワークスペース9を撮影用にする（Hyprland）

依頼：OBS がワークスペース9に開くようにし、撮影中は時間で画面を暗くしない・消さない。
- OBS のクラス名は `com.obsproject.Studio`（`hyprctl clients` で確認、obs-studio 33.0.1）。`hyprland.lua` に window rule `obs-recording-workspace` を追加：`com.obsproject.Studio` か `obs` を `workspace = "9"`・`idle_inhibit = "always"` にする
- 保険として `dpms-off-unless-fullscreen.sh` も変えた：ワークスペース9が見えているとき、または OBS が開いているときは画面を消さない
- 起動中の OBS をワークスペース5から9へ、フォーカスを動かさずに移した（Lua 設定なので `movetoworkspacesilent` は通らず、`hl.dsp.window.move({ workspace = 9, follow = false, window = "address:…" })` を使った）。reload 後、OBS は `inhibitingIdle: true`
- Super+9 は `for i = 1, 10` のバインドのままで、`hyprctl binds` でも focus に割り当たっている。キーバインドは変えていない
- `hyprctl reload` は ok、`configerrors` は空。スクリプトは画面を消す行を echo にした写しと、条件を入れ替えたテストで確かめた（OBS あり → 消さない、なし → 消す、ws9 が見えている → 消さない）。本物の 10 分無操作ではまだ確かめていない
- 新しく起動した OBS が9に開くかは、まだ確かめていない（今の OBS は手で移しただけ）
- コミットはローカルだけで、push していない

## 2026-12-07 .gitconfig から会社の情報を消す

依頼：公開している `.gitconfig` から会社名の入ったパスと会社のメールを消す。
- コミットしていなかった `.gitconfig` の変更は、gh の credential helper（`gh auth setup-git` が書くもの）の追加で、会社の情報とは関係なかった。このコミットには入れず、作業ツリーに残した（パスが `/usr/bin/gh` で Mac では合わないので、入れるならオーナーが判断）
- 会社の `includeIf` は `path` がコメントアウトされていて何も読んでいなかったので、そのまま削除（動きは変わらない）。仕事用の設定が要るときのために、末尾に `[include] path = ~/.gitconfig.local` を足した（リポジトリの外のファイル。無ければ無視される）
- 会社のメールアドレスは今のファイルにも `.gitconfig` の履歴にも見つからなかった。社名は今のファイル全体を grep して 0 件
- 過去のコミット（3 件）には社名入りのパスがまだ残る。履歴から消すには force push が要るので、やっていない（オーナーに確認待ち）

## 2026-12-07 全画面のときは画面を消さない（Hyprland）

依頼：全画面のウィンドウ（動画など）があるときは、時間がたっても暗くしない・消さない・ロックしない。それ以外は今までどおり。
- 調べたこと：Hyprland 0.57.2（Lua 設定）。`hyprland.lua` に `idle_inhibit = "fullscreen"` のルールは前から入っていて、効いていた（全画面の窓は `hyprctl getprop <窓> idle_inhibit` = 2、`hyprctl clients` で `inhibitingIdle: true`）。hypridle 0.1.8 は今の設定を読んでいる。暗くする仕組みは hypridle の「10 分で画面オフ」だけ（自動ロック・サスペンドは 12/2 に廃止済み）
- 試験用の hypridle（画面に触らず記録だけ、15 秒）を動かしたところ、全画面のブラウザがあるあいだ、`ignore_inhibit = true` の listener だけが発火し、inhibit に従う listener は発火しなかった → 今の状態では再現しなかった。ブラウザが動画再生で自分から inhibit を出していた可能性があり、ルールだけの場合（動画でない窓の全画面）は試していない
- 直したこと（保険）：hypridle の on-timeout を `.config/hypr/scripts/dpms-off-unless-fullscreen.sh` に替え、見えている workspace に全画面（最大化を含む）の窓があれば消さない。hypridle を起動し直し、`hyprctl reload`・`hyprctl configerrors` は空。判定の空打ちで「全画面あり → 消さない」「なし → 消す」を確かめた。本物の 10 分無操作ではまだ確かめていない
- コミット：`02ded7b`（12/7 に push）
- 次：また全画面で暗くなったら、そのときのアプリと全画面の仕方（アプリの全画面・Super+F など）を確かめる
