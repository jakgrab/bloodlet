#!/bin/sh
# Builds a fake home in a temporary folder, scans it with the built binary and compares the
# numbers with du. Run `blood build` first. Prints both numbers for each check.
#
# A file with two names is counted where the scanner meets it first. Folders are visited in
# reverse name order, so Library is done before Archive, and the link that Archive holds to a file
# in a finding is already counted in the finding. du of the finding counts it too.
set -u

here=$(cd "$(dirname "$0")" && pwd -P)
bin="${1:-$here/../bloodlet}"
[ -x "$bin" ] || { echo "no binary at $bin: run blood build" >&2; exit 2; }

fix=$(mktemp -d "${TMPDIR:-/tmp}/bloodlet-fixture.XXXXXX") || exit 2
fix=$(cd "$fix" && pwd -P)
cleanup() {
    chmod -R u+rwx "$fix" 2>/dev/null
    rm -rf "$fix"
}
trap cleanup EXIT INT TERM

home="$fix/home"
dd_dir="$home/Library/Developer/Xcode/DerivedData"
name=abcdefghijklmnopqrstuvwxyzab
project="$dd_dir/App-$name"

mkdir -p "$project/Build/Products" "$project/Build/many" "$project/Build/nested/deeper/still" \
    "$dd_dir/ModuleCache.noindex/sub" "$dd_dir/Fake-$name/Build" \
    "$home/Archive" "$home/locked" "$home/Documents" "$fix/outside"

printf '<?xml version="1.0"?>\n<plist version="1.0">\n<dict>\n\t<key>LastAccessedDate</key>\n\t<date>2026-11-02T09:05:57Z</date>\n\t<key>WorkspacePath</key>\n\t<string>/Users/x/App/App.xcodeproj</string>\n</dict>\n</plist>\n' > "$project/info.plist"
head -c 200000 /dev/urandom > "$project/Build/Products/app"
ln "$project/Build/Products/app" "$project/Build/Products/app_again"
ln "$project/Build/Products/app" "$home/Archive/outside_link"
printf 'x' > "$project/Build/sparse.bin"
dd if=/dev/null of="$project/Build/sparse.bin" bs=1 seek=104857600 2>/dev/null
# Long names, so that these listings are more than one 64 KiB chunk of the bulk read.
pad=$(printf 'n%.0s' $(seq 1 180))
i=0
while [ $i -lt 450 ]; do
    printf 'file %d' "$i" > "$project/Build/many/${pad}_$i"
    i=$((i + 1))
done
printf 'a' > "$project/Build/my file.txt"
printf 'b' > "$project/Build/héllo ✓.txt"
head -c 9000 /dev/urandom > "$project/Build/nested/deeper/still/leaf"
head -c 70000 /dev/urandom > "$dd_dir/ModuleCache.noindex/sub/m"
head -c 5000 /dev/urandom > "$dd_dir/Fake-$name/Build/x"
head -c 12000 /dev/urandom > "$dd_dir/notes"
head -c 33000 /dev/urandom > "$home/Archive/pair_a"
ln "$home/Archive/pair_a" "$home/Archive/pair_b"
head -c 4096 /dev/urandom > "$home/Documents/a.txt"
head -c 5000000 /dev/urandom > "$fix/outside/big"
ln -s "$fix/outside" "$home/link_to_outside"
head -c 4000 /dev/urandom > "$home/locked/secret"
chmod 000 "$home/locked"

out=$(HOME="$home" "$bin" scan "$home/")
status=$?
printf '%s\n' "$out"
echo "----"

failed=0
check() { # label scanner du
    if [ "$2" = "$3" ]; then
        echo "ok   $1: scanner $2, du $3"
    else
        echo "FAIL $1: scanner $2, du $3"
        failed=1
    fi
}
du_bytes() { echo $(( $(du -skx "$1" 2>/dev/null | cut -f1) * 1024 )); }

check "exit status (1 = something was skipped)" "$status" 1
check "total" "$(printf '%s\n' "$out" | sed -n 's/^Total: \([0-9]*\) bytes.*/\1/p')" "$(du_bytes "$home")"

findings=$(printf '%s\n' "$out" | awk '
    /^[^ ].*\(([0-9]+) bytes\)  .*  \[(Regrows|Review)\]$/ { match($0, /\([0-9]+ bytes\)/); bytes = substr($0, RSTART + 1, RLENGTH - 8); want = 1; next }
    want { sub(/^  /, ""); print bytes "\t" $0; want = 0 }')
count=0
while IFS="$(printf '\t')" read -r bytes path; do
    [ -n "$path" ] || continue
    count=$((count + 1))
    check "finding $path" "$bytes" "$(du_bytes "$path")"
done <<LIST
$findings
LIST
check "number of findings" "$count" 2

if printf '%s\n' "$out" | grep -qF "  $home/locked: permission denied"; then
    echo "ok   the unreadable folder is named"
else
    echo "FAIL the unreadable folder is not named"
    failed=1
fi
if printf '%s\n' "$out" | grep -qF "Fake-$name"; then
    echo "FAIL the decoy was reported"
    failed=1
else
    echo "ok   the decoy is not reported"
fi

exit $failed
