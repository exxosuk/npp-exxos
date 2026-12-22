#!/bin/bash
# nxtest.sh - checks the npp-exxos fixes under Wine with a drive X: that is taken away and put back. Run by hand; needs Xvfb :7, we.sh, wp5.
cd /home/claude/npp; export DISPLAY=:7; D=wp5/dosdevices/x:; pass=0; bad=0
f(){ xdotool search --onlyvisible --name "$1" 2>/dev/null | tail -1; }
ok(){ if [ "$2" = "$3" ]; then pass=$((pass+1)); echo "PASS $1"; else bad=$((bad+1)); echo "FAIL $1 | got: $2 | want: $3"; import -window root fail_$bad.png; fi; }
go(){ (setsid ./we.sh 'Z:\home\claude\npp\r\notepad++.exe' "$@" >/dev/null 2>&1 &); for i in $(seq 80); do [ -n "$(f 'Notepad\+\+')" ] && break; sleep .5; done; sleep 4; }
win(){ f 'Notepad\+\+'; }
quit(){ xdotool windowfocus $(win); sleep .5; xdotool key alt+F4; sleep 2; S=$(f '^Save$'); [ -n "$S" ] && echo "  (Save box)"; for i in $(seq 20); do pgrep -f 'r.notepad' >/dev/null || break; sleep .5; done; }
away(){ (setsid ./we.sh notepad >/dev/null 2>&1 &); for i in $(seq 20); do O=$(f Untitled); [ -n "$O" ] && break; sleep .5; done; sleep 1; xdotool windowfocus $O; sleep 1; }
back(){ xdotool mousemove 600 620 click 1; sleep .5; xdotool windowfocus $(win); sleep 4; }
fresh(){ pkill -f notepad; sleep 1; rm -rf r net; cp -r nx/app r; mkdir net; printf 'config on second PC\r\n' > net/SLOW.TXT; touch -d '2026-12-01 10:00:00' net/SLOW.TXT; ln -sfn $PWD/net $D; }
gone(){ rm -f $D; }; here(){ ln -sfn $PWD/net $D; }
title(){ xdotool getwindowname $(win) | sed 's/ - Notepad++.*//'; }
text(){ rm -f /tmp/clip; xdotool windowfocus $(win); sleep .3; xdotool key ctrl+a; sleep .3; xdotool key ctrl+c; sleep .6; timeout 5 xclip -o -selection clipboard 2>/dev/null | tr -d '\r' | head -1; }

echo "== 1 unedited, drive gone at start"; fresh; go 'X:\SLOW.TXT'; quit; gone; go; ok "tab kept" "$(title)" 'X:\SLOW.TXT'; ok "text shown" "$(text)" 'config on second PC'; ok "no question asked" "$(f 'inaccessible|Keep non|Reload')" ''
quit; go; ok "still there after a second start" "$(title)|$(text)" 'X:\SLOW.TXT|config on second PC'
echo "== 2 drive comes back, same file"; away; here; back; ok "no question" "$(f 'Keep non|Reload')" ''; ok "tab clean" "$(title)" 'X:\SLOW.TXT'
echo "== 3 drive comes back, file changed meanwhile"; fresh; go 'X:\SLOW.TXT'; quit; gone; printf 'newer text\r\n' > net/SLOW.TXT; go; ok "old text while away" "$(text)" 'config on second PC'; away; here; back; ok "no question" "$(f 'Keep non|Reload')" ''; ok "new text loaded" "$(title)|$(text)" 'X:\SLOW.TXT|newer text'
echo "== 4 edit while gone, then save when back"; fresh; go 'X:\SLOW.TXT'; quit; gone; go; xdotool windowfocus $(win); sleep .5; xdotool key ctrl+Home; xdotool type 'Z'; sleep 1; ok "marked unsaved" "$(title)" '*X:\SLOW.TXT'; away; here; back; ok "no question" "$(f 'Keep non|Reload')" ''; xdotool windowfocus $(win); sleep .5; xdotool key ctrl+s; sleep 2; ok "saved to the drive" "$(tr -d '\r' < net/SLOW.TXT)" 'Zconfig on second PC'; ok "clean after save" "$(title)" 'X:\SLOW.TXT'
echo "== 5 Keep makes a backup"; fresh; go 'X:\SLOW.TXT'; away; gone; back; K=$(f 'Keep non'); [ -n "$K" ] && { xdotool windowfocus $K; sleep .3; xdotool key y; for i in $(seq 20); do [ -z "$(f "Keep non")" ] && break; sleep .2; done; sleep 1; }; ok "backup made at once" "$(ls r/backup 2>/dev/null | grep -c SLOW)" 1; pkill -f 'notepad$'; quit; ok "no 'backup cannot be found' box" "$(f '^Save$')" ''; go; ok "text back" "$(title)|$(text)" '*X:\SLOW.TXT|config on second PC'
echo "== 6 closed tab is forgotten"; fresh; go 'X:\SLOW.TXT'; xdotool windowfocus $(win); xdotool key ctrl+w; sleep 1; quit; go; sleep 1; ok "copy deleted" "$(ls r/textcopies 2>/dev/null | wc -l)" 0
pkill -f notepad; echo "RESULT pass=$pass fail=$bad"
