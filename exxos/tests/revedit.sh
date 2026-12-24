#!/bin/bash
# revedit.sh - comparison: an ordinary EDITED tab, close, the file is changed outside before the next start. Otherwise as revive.sh.
# (original text) Keep a deleted file, close, the file comes back (same or newer text) before the next start. What is shown,
# and does Ctrl+S overwrite the newer file without asking? Run by hand: revive.sh <tree> <same|newer>. Needs Xvfb :7, we.sh, wp5, nx/app.
cd /home/claude/npp; export DISPLAY=:7
eval "$(sed -n '4,16p' nxtest.sh | grep -E '^(f|go|win|quit|away|back|title|text)\(\)')"
pkill -f 'r.notepad'; pkill -f 'notepad$'; sleep 1; rm -rf r kt; cp -r nx/app r; cp $1/PowerEditor/gcc/bin.gcc.x86_64/notepad++.exe r/; mkdir kt; printf 'old text\r\n' > kt/KEEP.TXT; touch -d '2026-12-01 10:00' kt/KEEP.TXT
go 'Z:\home\claude\npp\kt\KEEP.TXT'; xdotool windowfocus $(win); sleep .4; xdotool key ctrl+Home; xdotool type Z; sleep 1; sleep 10
xdotool windowfocus $(win); sleep .4; xdotool key alt+F4; sleep 5; pkill -f 'r.notepad'; sleep 1
[ "$2" = newer ] && printf 'NEWER text\r\n' > kt/KEEP.TXT || { printf 'old text\r\n' > kt/KEEP.TXT; touch -d '2026-12-01 10:00' kt/KEEP.TXT; }
go; Q=$(xdotool getwindowname $(f 'Reload|Keep non|^Save') 2>/dev/null); T=$(title); X=$(text); import -window root revedit_$1_$2.png
xdotool windowfocus $(win); sleep .3; xdotool key ctrl+s; sleep 2; B=$(f 'Reload|^Save|modified|Conflict'); [ -n "$B" ] && BN=$(xdotool getwindowname $B); import -window root revedit_$1_$2_saved.png
echo "$1 | file came back $2 | asked at start: ${Q:-nothing} | tab: $T | text: $X | box on Ctrl+S: ${BN:-none} | file on disk after Ctrl+S: $(tr -d '\r' < kt/KEEP.TXT)"; pkill -f 'r.notepad'
