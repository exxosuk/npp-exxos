#!/bin/bash
# ndtest.sh - the empty floppy drive test, run by hand: ndtest.sh <tag> <notepad++.exe>. Uses nd/ (simulated drive A:), wp5, Xvfb :7.
# Counts "No Disk" boxes at start, on switching away and back, and on saving. Cancels each box; 15 in a row counts as endless.
# Writes ndlog_<tag>_<step>.txt and nd_<tag>_<step>.png.
cd /home/claude/npp; export DISPLAY=:7; T=$1
f(){ xdotool search --onlyvisible --name "$1" 2>/dev/null | tail -1; }
W(){ env -i HOME=/root USER=root PATH=/usr/bin:/bin DISPLAY=:7 LANG=C.UTF-8 LC_ALL=C.UTF-8 WINEDEBUG=-all WINEPREFIX=$PWD/wp5 /usr/lib/wine/wine64 "$@"; }
go(){ (setsid bash -c "$(declare -f W); W 'Z:\home\claude\npp\nd\launch.exe' 'Z:\home\claude\npp\r\notepad++.exe' $1" >/dev/null 2>&1 &); for i in $(seq 60); do [ -n "$(f 'Notepad\+\+')$(f '^No Disk$')" ] && break; sleep .5; done; }
win(){ f 'Notepad\+\+'; }
boxes(){ local n=0 idle=0; while [ $idle -lt ${2:-12} ] && [ $n -lt 15 ]; do B=$(f '^No Disk$'); if [ -n "$B" ]; then n=$((n+1)); idle=0; [ $n = 1 ] && import -window root nd_${T}_$1.png; xdotool windowfocus $B; sleep .2; xdotool key Escape; for i in $(seq 30); do xdotool getwindowname $B 2>/dev/null | grep -q 'No Disk' || break; sleep .1; done; else idle=$((idle+1)); sleep .5; fi; done
  cp nd/log.txt ndlog_${T}_$1.txt 2>/dev/null; echo "$T | $1 | boxes: $n$([ $n -ge 15 ] && echo ' (endless)') | drive checks: $(grep -c SHOWN nd/log.txt 2>/dev/null) loud, $(grep -c quiet nd/log.txt 2>/dev/null) quiet | tab: $(xdotool getwindowname $(win) 2>/dev/null | sed 's/ - Notepad++.*//') | other box: $(f 'Keep non|inaccessible|Save failed|Reload|cannot be|^ERROR|Open File')"; : > nd/log.txt; }
stop(){ pkill -f 'r.notepad'; pkill -f 'nd.box'; pkill -f winecfg; pkill -f 'notepad$'; sleep 2; }
stop; rm -rf r flop nd/EMPTY nd/log.txt; cp -r nx/app r; cp "$2" r/notepad++.exe; mkdir flop; printf 'floppy file\r\n' > flop/README.TXT; ln -sfn $PWD/flop wp5/dosdevices/a:
go 'A:\\README.TXT'; sleep 4; echo "$T | opened with the disk in | tab: $(xdotool getwindowname $(win) | sed 's/ - Notepad++.*//')"
# 1 disk out while open, switch away and back
touch nd/EMPTY; (setsid bash -c "$(declare -f W); W notepad" >/dev/null 2>&1 &); for i in $(seq 20); do O=$(f Untitled); [ -n "$O" ] && break; sleep .5; done; sleep 1; xdotool windowfocus $O; sleep 1; xdotool mousemove 600 620 click 1; sleep .5; [ -z "$(f '^No Disk$')" ] && xdotool windowfocus $(win); boxes switchback
K=$(f 'Keep non'); [ -n "$K" ] && { xdotool windowfocus $K; sleep .3; xdotool key y; sleep 1; boxes afterkeep 6; }; pkill -f 'notepad$'
# 2 save with the disk out
xdotool mousemove 600 620 click 1; sleep .3; xdotool windowfocus $(win); sleep .5; xdotool key ctrl+Home; xdotool type Z; sleep .5; xdotool key ctrl+s; boxes save; import -window root nd_${T}_saveend.png
stop
# 3 start with the disk out
rm -f nd/EMPTY; rm -rf r; cp -r nx/app r; cp "$2" r/notepad++.exe; go 'A:\\README.TXT'; sleep 4; xdotool windowfocus $(win); sleep .3; xdotool key alt+F4; sleep 5; touch nd/EMPTY; : > nd/log.txt; go ''; boxes start; import -window root nd_${T}_startend.png
stop; rm -f nd/EMPTY
