#!/bin/bash

# Focus on Claude Plugin - Pause media and bring the running terminal/IDE to foreground
# Works on macOS

# Pause media system-wide using nowplaying-cli
# Install: brew install nowplaying-cli
pause_media() {
    nowplaying-cli pause 2>/dev/null
}

# Bring the parent application (terminal/IDE running Claude) to foreground
bring_parent_app_to_foreground() {
    # Method 1: Use TERM_PROGRAM (set by most terminals/IDEs)
    if [[ -n "$TERM_PROGRAM" ]]; then
        case "$TERM_PROGRAM" in
            "Apple_Terminal") osascript -e 'tell application "Terminal" to activate' ;;
            "iTerm.app") osascript -e 'tell application "iTerm2" to activate' ;;
            "vscode") osascript -e 'tell application "Visual Studio Code" to activate' ;;
            "WarpTerminal") osascript -e 'tell application "Warp" to activate' ;;
            *) osascript -e "tell application \"$TERM_PROGRAM\" to activate" ;;
        esac
        return 0
    fi

    # Method 2: Use bundle identifier if available
    if [[ -n "$__CFBundleIdentifier" ]]; then
        osascript -e "tell application id \"$__CFBundleIdentifier\" to activate" 2>/dev/null
        return 0
    fi

    # Method 3: Walk up process tree to find parent app
    local pid=$$
    for _ in {1..15}; do
        pid=$(ps -o ppid= -p "$pid" 2>/dev/null | tr -d ' ')
        [[ -z "$pid" || "$pid" -le 1 ]] && break

        local cmd=$(ps -o comm= -p "$pid" 2>/dev/null | xargs basename 2>/dev/null)
        if [[ -n "$cmd" ]]; then
            osascript -e "tell application \"$cmd\" to activate" 2>/dev/null && return 0
        fi
    done
}

# Main
sleep 0.2
pause_media &
bring_parent_app_to_foreground
wait
exit 0
