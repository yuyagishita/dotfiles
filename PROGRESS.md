# 進み具合

新しいものを上に足す。

## 2026-12-07 全画面のときは画面を消さない（Hyprland）

依頼：全画面のウィンドウ（動画など）があるときは、時間がたっても暗くしない・消さない・ロックしない。それ以外は今までどおり。
- 調べたこと：Hyprland 0.57.2（Lua 設定）。`hyprland.lua` に `idle_inhibit = "fullscreen"` のルールは前から入っていて、効いていた（全画面の窓は `hyprctl getprop <窓> idle_inhibit` = 2、`hyprctl clients` で `inhibitingIdle: true`）。hypridle 0.1.8 は今の設定を読んでいる。暗くする仕組みは hypridle の「10 分で画面オフ」だけ（自動ロック・サスペンドは 12/2 に廃止済み）
- 試験用の hypridle（画面に触らず記録だけ、15 秒）を動かしたところ、全画面のブラウザがあるあいだ、`ignore_inhibit = true` の listener だけが発火し、inhibit に従う listener は発火しなかった → 今の状態では再現しなかった。ブラウザが動画再生で自分から inhibit を出していた可能性があり、ルールだけの場合（動画でない窓の全画面）は試していない
- 直したこと（保険）：hypridle の on-timeout を `.config/hypr/scripts/dpms-off-unless-fullscreen.sh` に替え、見えている workspace に全画面（最大化を含む）の窓があれば消さない。hypridle を起動し直し、`hyprctl reload`・`hyprctl configerrors` は空。判定の空打ちで「全画面あり → 消さない」「なし → 消す」を確かめた。本物の 10 分無操作ではまだ確かめていない
- コミット：`02ded7b`（12/7 に push）
- 次：また全画面で暗くなったら、そのときのアプリと全画面の仕方（アプリの全画面・Super+F など）を確かめる
