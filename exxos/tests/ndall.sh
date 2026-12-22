#!/bin/bash
# ndall.sh - ndtest.sh for the original, xomx's fix and ours. Run by hand.
cd /home/claude/npp; rm -f /tmp/.X7-lock /tmp/.X11-unix/X7; setsid Xvfb :7 -screen 0 1280x800x24 >/dev/null 2>&1 & sleep 3; for t in ${@:-stock xomx src}; do bash ndtest.sh $t $t/PowerEditor/gcc/bin.gcc.x86_64/notepad++.exe; done
