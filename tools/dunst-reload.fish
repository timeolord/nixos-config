# restart dunst and fire a round of test notifications at each urgency
pkill dunst
dunst &
disown
for i in (seq 9)
    set -l urgency (string split ' ' 'critical normal low')[(math "($i - 1) % 3 + 1")]
    notify-desktop -u $urgency "Test message: $urgency test $i"
end
