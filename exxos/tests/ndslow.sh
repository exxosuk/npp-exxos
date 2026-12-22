#!/bin/bash
# ndslow.sh - time to start with an A: tab and an empty drive that takes 1 second per answer. Run by hand: ndslow.sh <tree>...
cd /home/claude/npp; rm -f /tmp/.X7-lock; pgrep Xvfb >/dev/null || { setsid Xvfb :7 -screen 0 1280x800x24 >/dev/null 2>&1 & sleep 3; }
sed '/^stop; rm -rf r/,$d' ndtest.sh > /tmp/lib.sh
for t in "$@"; do set -- $t; . /tmp/lib.sh; E=$t/PowerEditor/gcc/bin.gcc.x86_64/notepad++.exe; stop; rm -f nd/EMPTY nd/SLOW nd/log.txt; rm -rf r; cp -r nx/app r; cp $E r/notepad++.exe
ln -sfn $PWD/flop wp5/dosdevices/a:; go 'A:\\README.TXT'; sleep 4; xdotool windowfocus $(win); sleep .3; xdotool key alt+F4; sleep 5; touch nd/EMPTY nd/SLOW; : > nd/log.txt; S=$(date +%s.%N); go ''; for i in $(seq 200); do xdotool getwindowname $(win) 2>/dev/null | grep -q "README\|new 1" && break; sleep .2; done
echo "$t: window with tab after $(echo "$(date +%s.%N)-$S" | bc) s"; sleep 25; echo "checks: $(wc -l < nd/log.txt)"; awk 'NR==1{a=$1}{printf "%.1fs %s %s %s %s\n",($1-a)/1000,$2,$3,$4,$5}' nd/log.txt; import -window root nds_$t.png; stop; done; rm -f nd/EMPTY nd/SLOW
