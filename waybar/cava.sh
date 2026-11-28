#!/bin/bash

bar="▁▂▃▄▅▆▇█"
dict="s/;//g;"

i=0
while [ $i -lt ${#bar} ]; do
    dict="${dict}s/$i/${bar:$i:1}/g;"
    i=$((i+1))
done

config_file="/tmp/polybar_cava_config"
cat > "$config_file" <<'EOF'
[general]
bars = 18

[output]
method = raw
raw_target = /dev/stdout
data_format = ascii
ascii_max_range = 7
EOF

# wait for audio server (skipped if pactl is missing)
if command -v pactl >/dev/null 2>&1; then
    until pactl info >/dev/null 2>&1; do sleep 1; done
fi

# restart cava if it dies at boot
while true; do
    cava -p "$config_file" | while read -r line; do
        echo "$line" | sed "$dict"
    done
    sleep 1
done
