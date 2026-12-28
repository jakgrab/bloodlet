#!/bin/zsh
# Frame times of Bloodlet's own window while it scans a made-up home folder, then at rest, with an
# organ lit, and with the list of an organ open. It also saves a
# screenshot of each state, of keyboard focus and of Reduce Motion.
#
#   tools/measure_app.sh OUT_DIR [RUNS]
#
# The home folder is built in a temporary folder and removed afterwards. Nothing is read from your
# own home folder. A run puts a window in front of everything for 30 seconds, so ask before you start one.
# Leave the Mac alone while it runs: a window that is covered stops drawing.
set -e
out=${1:a}; runs=${2:-3}
cd ${0:A:h}/..
mkdir -p $out
tmp=$(mktemp -d)
trap 'chmod -R u+rwx $tmp 2>/dev/null; rm -rf $tmp' EXIT
python3 tools/fake_home.py $tmp/home
blood build -o $out/bloodlet --release
clang -dynamiclib -fobjc-arc -Wno-deprecated-declarations -framework AppKit -framework Metal -framework QuartzCore tools/frame_probe.m -o $out/probe.dylib

script="0.5 move 640 700; 0.6 mark scanning; 3 mark -; 3.1 shot $out/scanning.png; \
10 shot $out/settled.png; 10.5 mark idle; 13.5 mark -; \
13.6 move 950 152; 14.6 shot $out/hover.png; 15 mark hover; 18 mark -; \
18.1 click 1144 758; 19.6 shot $out/unread.png; 19.7 click 1144 758; \
21 click 756 640; 21.1 move 640 760; 22.6 shot $out/panel.png; 23 mark panel; 26 mark -; \
26.1 key 48; 26.3 key 48; 26.5 key 48; 27.5 shot $out/focus.png; \
27.6 key 53; 27.7 still 1; 29 shot $out/still.png; 29.5 quit"

pmset -g batt | head -1
caffeinate -u -t 2 || true; caffeinate -d -w $$ &
for i in {1..$runs}; do
    HOME=$tmp/home PROBE_OUT=$out/app-$i.csv PROBE_SCRIPT=$script DYLD_INSERT_LIBRARIES=$out/probe.dylib $out/bloodlet 2>$out/err-$i.txt
done
if grep "can't compile the shaders" $out/err-*.txt; then
    echo "measure_app: these are not the frame times of the real body" >&2
    exit 1
fi
python3 tools/frames.py $out/app-*.csv
! grep -l '^sight,,[^,]*,0' $out/app-*.csv
