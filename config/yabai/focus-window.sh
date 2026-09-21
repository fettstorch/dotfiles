#!/bin/sh

set -u

direction=${1:-}

case "$direction" in
    north | east | south | west) ;;
    *)
        echo "usage: $0 north|east|south|west" >&2
        exit 2
        ;;
esac

# Keep yabai's BSP-aware navigation while there is a window in this direction
# on the current display.
if yabai -m window --focus "$direction" 2>/dev/null; then
    exit 0
fi

source_frame=$(
    yabai -m query --windows --window 2>/dev/null |
        jq -c '.frame' 2>/dev/null
) || source_frame=

target_display=$(
    yabai -m query --displays --display "$direction" 2>/dev/null |
        jq -r '.index' 2>/dev/null
) || target_display=

# Without a focused window/frame there is no geometry to compare. Preserve the
# old fallback in that unusual case.
if [ -z "$source_frame" ] || [ -z "$target_display" ]; then
    exec yabai -m display --focus "$direction"
fi

target_window=$(
    yabai -m query --windows --display "$target_display" 2>/dev/null |
        jq -er --argjson source "$source_frame" --arg direction "$direction" '
            def gap($a1; $a2; $b1; $b2):
                if $a2 < $b1 then $b1 - $a2
                elif $b2 < $a1 then $a1 - $b2
                else 0
                end;

            def center_distance($a1; $a2; $b1; $b2):
                (($a1 + $a2) - ($b1 + $b2)) | fabs;

            [
                .[]
                | select(
                    ."is-visible"
                    and (."is-minimized" | not)
                    and (."is-hidden" | not)
                )
                | .frame as $target
                | gap(
                    $source.x;
                    $source.x + $source.w;
                    $target.x;
                    $target.x + $target.w
                  ) as $x_gap
                | gap(
                    $source.y;
                    $source.y + $source.h;
                    $target.y;
                    $target.y + $target.h
                  ) as $y_gap
                | {
                    id,
                    score: [
                        ($x_gap * $x_gap) + ($y_gap * $y_gap),
                        if $direction == "east" or $direction == "west" then
                            center_distance(
                                $source.y;
                                $source.y + $source.h;
                                $target.y;
                                $target.y + $target.h
                            )
                        else
                            center_distance(
                                $source.x;
                                $source.x + $source.w;
                                $target.x;
                                $target.x + $target.w
                            )
                        end,
                        .id
                    ]
                  }
            ]
            | sort_by(.score)
            | .[0].id
        ' 2>/dev/null
) || target_window=

if [ -n "$target_window" ] && yabai -m window --focus "$target_window" 2>/dev/null; then
    exit 0
fi

# An empty target display (or a window disappearing between query and focus)
# should still behave like the original binding.
exec yabai -m display --focus "$direction"
