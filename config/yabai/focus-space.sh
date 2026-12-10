#!/bin/sh

set -eu

action=${1:-}
direction=${2:-}

case "$action:$direction" in
    focus:prev | focus:next | move:prev | move:next) ;;
    *)
        echo "usage: $0 focus|move prev|next" >&2
        exit 2
        ;;
esac

if [ "$direction" = prev ]; then
    arrow=left
else
    arrow=right
fi

if focused_window=$(yabai -m query --windows --window 2>/dev/null); then
    window_and_display=$(printf '%s\n' "$focused_window" | jq -r '[.id, .display] | @tsv')
    read -r window display <<EOF
$window_and_display
EOF
else
    [ "$action" = focus ] || exit 0
    exec skhd -k "ctrl - $arrow"
fi

if [ "$action" = focus ]; then
    # macOS switches Spaces on the display under the pointer. Use the native
    # shortcut, moving the pointer only when it is on a different display.
    pointer_display=$(yabai -m query --displays --display mouse | jq -r '.index')
    if [ "$pointer_display" != "$display" ]; then
        frame=$(yabai -m query --displays --display "$display" | jq -c '.frame')
        /usr/bin/osascript -l JavaScript - "$frame" <<'JXA'
ObjC.import('CoreGraphics')

function run(argv) {
    const {x, y, w, h} = JSON.parse(argv[0])
    const result = $.CGWarpMouseCursorPosition($.CGPointMake(x + w / 2, y + h / 2))
    if (result !== 0) throw new Error(`Could not move pointer: ${result}`)
}
JXA
    fi
    exec skhd -k "ctrl - $arrow"
fi

spaces=$(yabai -m query --spaces --display "$display")
target=$(
    printf '%s\n' "$spaces" |
        jq -r --arg direction "$direction" '
            sort_by(.index) as $spaces
            | ($spaces | map(."is-visible") | index(true)) as $current
            | select($current != null)
            | ($current + (if $direction == "prev" then -1 else 1 end)) as $next
            | select($next >= 0 and $next < ($spaces | length))
            | $spaces[$next].index
        '
)

[ -n "$target" ] || exit 0

exec yabai -m window "$window" --space "$target"
