#!/bin/bash
exec env -i HOME=/root USER=root PATH=/usr/bin:/bin DISPLAY=:7 LANG=C.UTF-8 LC_ALL=C.UTF-8 WINEDEBUG=-all WINEPREFIX=/home/claude/npp/wp5 /usr/lib/wine/wine64 "$@"
