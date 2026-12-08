#!/usr/bin/env bash
# hypridle から呼ぶ。見えている workspace に全画面 (最大化を含む) の窓があれば画面を消さない。
# idle_inhibit の窓ルールが効かなかったときの保険。
# 撮影用の workspace 9 が見えているときと、OBS が録画しているときも消さない（開いているだけなら消す）。

# OBS が録画中か: OBS かその子プロセス（mkv などは obs-ffmpeg-mux が書く）が
# 動画ファイルを書き込み用に開いていれば録画中とみなす。websocket（パスワードが要る）を使わず、/proc だけで見る。
obs_recording() {
    local obs pid fd flags target
    for obs in $(pgrep -x obs); do
    for pid in "$obs" $(pgrep -P "$obs"); do
        for fd in /proc/"$pid"/fd/*; do
            target=$(readlink "$fd") || continue
            [[ "$target" =~ \.(mkv|mp4|mov|flv|ts|m3u8|m4v|webm)$ ]] || continue
            flags=$(awk '/^flags:/ { print $2 }' "/proc/$pid/fdinfo/${fd##*/}" 2>/dev/null) || continue
            # 下 2 ビットが 0 (O_RDONLY) 以外なら書き込み用
            (( (8#${flags:-0} & 3) != 0 )) && return 0
        done
    done
    done
    return 1
}

visible=$(hyprctl monitors -j | jq -c '[.[] | .activeWorkspace.id, .specialWorkspace.id]')

if jq -e 'index(9)' <<<"$visible" >/dev/null; then
    exit 0
fi

if obs_recording; then
    exit 0
fi

if hyprctl clients -j | jq -e --argjson visible "$visible" \
    'any(.[]; .fullscreen > 0 and (.workspace.id as $id | $visible | index($id)))' >/dev/null; then
    exit 0
fi

hyprctl dispatch 'hl.dsp.dpms({ action = "off" })'
