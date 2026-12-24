#!/bin/bash
# rtest.sh - a kept file comes back. Run by hand: rtest.sh <tree>. Needs we.sh, wp5, nx/app; starts Xvfb :7 if needed. Prints PASS or FAIL lines.
cd /home/claude/npp; export DISPLAY=:7; pgrep Xvfb >/dev/null || { rm -f /tmp/.X7-lock; setsid Xvfb :7 -screen 0 1280x800x24 >/dev/null 2>&1 & sleep 3; }
pass=0; bad=0; eval "$(sed -n '4,16p' nxtest.sh | grep -E '^(f|ok|go|win|quit|away|back|title|text)\(\)')"
P='Z:\home\claude\npp\kt\KEEP.TXT'; disk(){ tr -d '\r' < kt/KEEP.TXT 2>/dev/null; }
box(){ B=$(f 'Reload'); [ -n "$B" ] && { xdotool windowfocus $B; sleep .3; xdotool key $1; sleep 1.5; }; }
keep(){ pkill -f 'r.notepad'; pkill -f 'notepad$'; sleep 1; rm -rf r kt; cp -r nx/app r; cp $T/PowerEditor/gcc/bin.gcc.x86_64/notepad++.exe r/; mkdir kt; printf 'old text\r\n' > kt/KEEP.TXT; printf 'second file\r\n' > kt/TWO.TXT; touch -d '2026-12-01 10:00' kt/*.TXT
  go "$P" $1; [ -n "$1" ] && { xdotool windowfocus $(win); xdotool key ctrl+Prior; sleep 1; }; away; rm kt/KEEP.TXT; back; K=$(f 'Keep non'); ok "asked to keep" "$([ -n "$K" ] && echo yes)" yes; xdotool windowfocus $K; sleep .3; xdotool key y; sleep 1; }
T=$1
echo "== A back with newer text, answer Yes"; keep; pkill -f 'notepad$'; quit; printf 'NEWER text\r\n' > kt/KEEP.TXT; go; ok "asks to reload" "$([ -n "$(f Reload)" ] && echo yes)" yes; import -window root rtest_ask.png; box y; ok "newer text shown" "$(text)" 'NEWER text'; ok "file untouched" "$(disk)" 'NEWER text'
echo "== B back with newer text, answer No"; keep; pkill -f 'notepad$'; quit; printf 'NEWER text\r\n' > kt/KEEP.TXT; go; box n; ok "old text kept" "$(title)|$(text)" "*$P|old text"; ok "not asked again" "$(f Reload)" ''; ok "file untouched" "$(disk)" 'NEWER text'
quit; go; ok "old text still there after another start" "$(text)" 'old text'; ok "file still untouched" "$(disk)" 'NEWER text'
echo "== C back with the same text"; keep; pkill -f 'notepad$'; quit; printf 'old text\r\n' > kt/KEEP.TXT; go; ok "no question" "$(f 'Reload|Keep non')" ''; ok "normal tab" "$(title)|$(text)" "$P|old text"
echo "== D edited after Keep, then back with newer text"; keep; pkill -f 'notepad$'; xdotool mousemove 600 620 click 1; xdotool windowfocus $(win); sleep .4; xdotool key ctrl+Home; xdotool type Z; sleep 10; quit; printf 'NEWER text\r\n' > kt/KEEP.TXT; go; ok "asks to reload" "$([ -n "$(f Reload)" ] && echo yes)" yes; box n; ok "my edit kept" "$(text)" 'Zold text'
echo "== E still gone"; keep; pkill -f 'notepad$'; quit; go; ok "no question" "$(f 'Reload|Keep non')" ''; ok "old text shown" "$(title)|$(text)" "*$P|old text"
echo "== F comes back while Notepad++ is running"; keep; printf 'NEWER text\r\n' > kt/KEEP.TXT; pkill -f 'notepad$'; sleep 1; away; back; ok "asks to reload" "$([ -n "$(f Reload)" ] && echo yes)" yes; box n; ok "old text kept" "$(text)" 'old text'
# G, a kept tab that is not in front: see rg2.sh
echo "== H slow to answer, then No"; keep; pkill -f 'notepad$'; quit; printf 'NEWER text\r\n' > kt/KEEP.TXT; go; sleep 12; ok "backup still there while asking" "$(ls r/backup | wc -l)" 1; box n; ok "old text kept" "$(title)|$(text)" "*$P|old text"; xdotool windowfocus $(win); sleep .3; xdotool key alt+F4; sleep 4; ok "no 'backup cannot be found' box" "$(f '^Save$')" ''; quit; go; ok "old text after another start" "$(text)" 'old text'; ok "file untouched" "$(disk)" 'NEWER text'
pkill -f 'r.notepad'; pkill -f 'notepad$'; echo "RESULT pass=$pass fail=$bad"
