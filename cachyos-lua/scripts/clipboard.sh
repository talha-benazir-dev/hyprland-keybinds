#!/usr/bin/env bash
# Clipboard history picker (cliphist + fuzzel), with noctalia fallback.
# Omarchy equivalent: SUPER+CTRL+V quickshell clipboard panel.
set -euo pipefail

if command -v cliphist >/dev/null 2>&1 && command -v fuzzel >/dev/null 2>&1; then
    cliphist list | fuzzel --dmenu | cliphist decode | wl-copy
else
    noctalia msg panel-toggle clipboard
fi
