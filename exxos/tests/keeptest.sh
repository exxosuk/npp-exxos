#!/bin/bash
# keeptest.sh - issue 18797: open a file, delete it, choose Keep, wait <s>, close (No if asked), start again. Run by hand: keeptest.sh <tree> <s>.
# Needs Xvfb :7, we.sh, wp5, nx/app. Prints one line per run and saves keep_<tree>_<s>.png.
cd /home/claude/npp; export DISPLAY=:7
eval "$(sed -n '4,16p' nxtest.sh | grep -E '^(f|go|win|quit|away|back|title|text)\(\)')"
pkill -f 'r.notepad'; pkill -f 'notepad$'; sleep 1; rm -rf r kt; cp -r nx/app r; cp $1/PowerEditor/gcc/bin.gcc.x86_64/notepad++.exe r/; mkdir kt; printf 'only copy left\r\n' > kt/KEEP.TXT
go 'Z:\home\claude\npp\kt\KEEP.TXT'; T0=$(title); away; rm kt/KEEP.TXT; back; K=$(f 'Keep non'); [ -n "$K" ] && { xdotool windowfocus $K; sleep .3; xdotool key y; sleep .6; }
Q=$([ -n "$K" ] && echo asked || echo "not asked"); pkill -f 'notepad$'; sleep $2; B=$(ls r/backup 2>/dev/null | wc -l)
xdotool windowfocus $(win); sleep .4; xdotool key alt+F4; sleep 3; S=$(f '^Save$'); [ -n "$S" ] && { import -window root keep_$1_$2.png; xdotool windowfocus $S; sleep .3; xdotool key n; }; sleep 4; pkill -f 'r.notepad'; sleep 1
go; echo "$1 | wait $2 s | opened: $T0 | $Q | backups before closing: $B | 'backup cannot be found' box: $([ -n "$S" ] && echo yes || echo no) | after restart: $(title) | text: $(text)"; pkill -f 'r.notepad'
