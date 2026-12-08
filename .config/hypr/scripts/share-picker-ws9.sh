#!/usr/bin/env bash
# custom_picker_binary for xdph: share workspace 9 without showing the picker.
# xdph does not tell the picker which app asked, so every request gets ws9.
# Output format follows xdph 1.5.0 (src/shared/ScreencopyShared.cpp):
#   [SELECTION]<flags>/workspace:<name>   flag "r" = allow restore token
# If ws9 is not offered, fall back to the normal picker.

if [[ "$XDPH_WORKSPACE_SHARING_LIST" == *"[HN>]9[HN>]"* || "$XDPH_WORKSPACE_SHARING_LIST" == "9[HN>]"* ]]; then
    echo "[SELECTION]r/workspace:9"
else
    exec hyprland-share-picker "$@"
fi
