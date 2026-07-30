#!/bin/sh

set -eu

direction=${1:-}

case "$direction" in
    prev | next) ;;
    *)
        echo "usage: $0 prev|next" >&2
        exit 2
        ;;
esac

focused_window=$(yabai -m query --windows --window 2>/dev/null || true)

if [ -n "$focused_window" ]; then
    display=$(printf '%s\n' "$focused_window" | jq -r '.display')
else
    display=$(yabai -m query --displays --display | jq -r '.index')
fi

spaces=$(yabai -m query --spaces --display "$display")
target=$(
    printf '%s\n' "$spaces" |
        jq -r --arg direction "$direction" '
            map(.index) as $spaces
            | map(select(."is-visible"))[0].index as $current
            | ($spaces | index($current)) as $position
            | if $direction == "prev" and $position > 0 then
                  $spaces[$position - 1]
              elif $direction == "next"
                   and $position < ($spaces | length) - 1 then
                  $spaces[$position + 1]
              else
                  empty
              end
        '
)

if [ -n "$target" ]; then
    yabai -m space --focus "$target"
fi
