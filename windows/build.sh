#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
if [[ ${1:-} != --reuse ]]; then bash export.sh; fi
cc -Wall -Wextra -Werror -Ibuild src/test.c -o build/test
build/test
python3 src/resources.py
zig cc -target x86_64-windows-gnu -Ibuild -std=c11 -Wall -Wextra -Werror \
    -O2 -g0 -Wl,--subsystem,windows src/main.c build/assets.res \
    -o build/Shushu.exe -luser32 -lgdi32 -lole32 -lwindowscodecs
python3 - <<'PY'
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
with ZipFile("build/Shushu-Windows-x64-5.1.zip", "w", ZIP_DEFLATED) as z:
    z.write("build/Shushu.exe", "Shushu.exe")
    z.writestr("README.txt", Path("README.txt").read_text().replace("\n", "\r\n").encode("utf-8-sig"))
PY
