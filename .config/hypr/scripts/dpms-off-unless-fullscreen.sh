#!/usr/bin/env bash
# hypridle から呼ぶ。見えている workspace に全画面 (最大化を含む) の窓があれば画面を消さない。
# idle_inhibit の窓ルールが効かなかったときの保険。
# 撮影用の workspace 9 が見えているときと、OBS が開いているときも消さない。

visible=$(hyprctl monitors -j | jq -c '[.[] | .activeWorkspace.id, .specialWorkspace.id]')

if jq -e 'index(9)' <<<"$visible" >/dev/null; then
    exit 0
fi

if hyprctl clients -j | jq -e --argjson visible "$visible" \
    'any(.[]; (.fullscreen > 0 and (.workspace.id as $id | $visible | index($id)))
              or (.class | test("^(com\\.obsproject\\.Studio|obs)$")))' >/dev/null; then
    exit 0
fi

hyprctl dispatch 'hl.dsp.dpms({ action = "off" })'
