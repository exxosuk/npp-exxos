#!/bin/bash
# updtest.sh - opens "Update Notepad++" and Debug Info of a build under Wine and saves screenshots. Run by hand: updtest.sh <exe folder> <tag>.
# Reads: the given program folder, the live version.txt on GitHub. Writes: upd_<tag>.png, menu_<tag>.png, dbg_<tag>.png. Needs Xvfb :7, wp5.
cd /home/claude/npp; export DISPLAY=:7
f(){ xdotool search --onlyvisible --name "$1" 2>/dev/null | tail -1; }
pkill -f notepad; sleep 1; rm -rf u; cp -r nx/app u; cp "$1/notepad++.exe" u/
printf '<?xml version="1.0"?>\n' > u/disableNppAutoUpdate.xml
(setsid env -i HOME=/root USER=root PATH=/usr/bin:/bin DISPLAY=:7 LANG=C.UTF-8 LC_ALL=C.UTF-8 WINEDEBUG=-all WINEPREFIX=$PWD/wp5 http_proxy=$HTTPS_PROXY https_proxy=$HTTPS_PROXY /usr/lib/wine/wine64 'Z:\home\claude\npp\u\notepad++.exe' >/dev/null 2>&1 &)
for i in $(seq 60); do [ -n "$(f 'Notepad\+\+')" ] && break; sleep .5; done; sleep 5; N=$(f 'Notepad\+\+')
xdotool windowfocus $N; sleep .5; xdotool key alt; sleep .3; xdotool key shift+slash; sleep 1.5; import -window root menu_$2.png; xdotool key Escape Escape Escape; sleep .5
xdotool windowfocus $N; sleep .3; xdotool key alt; sleep .3; xdotool key shift+slash; sleep 1; for i in 1 2 3 4 5; do xdotool key Down; sleep .15; done; xdotool key Return
for i in $(seq 60); do [ -n "$(f 'npp-exxos update')" ] && break; sleep .5; done; sleep 1; import -window root upd_$2.png; echo "$2: box: $(xdotool getwindowname $(f 'npp-exxos update') 2>/dev/null)"
B=$(f 'npp-exxos update'); [ -n "$B" ] && { xdotool windowfocus $B; sleep .3; xdotool key n; xdotool key Escape; sleep 1; }
xdotool windowfocus $N; sleep .3; xdotool key alt; sleep .3; xdotool key shift+slash; sleep 1; for i in 1 2 3 4 5 6; do xdotool key Down; sleep .15; done; xdotool key Return; sleep 3
xdotool windowfocus $(f 'Debug Info'); xdotool key ctrl+Home; sleep .5; import -window root dbg_$2.png; pkill -f notepad
