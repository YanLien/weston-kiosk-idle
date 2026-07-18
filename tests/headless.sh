#!/bin/sh
set -eu

module_path=${1:-./kiosk-idle.so}
module_path=$(realpath "$module_path")
runtime_dir=$(mktemp -d "${TMPDIR:-/tmp}/weston-kiosk-idle.XXXXXX")
log_file=$(mktemp "${TMPDIR:-/tmp}/weston-kiosk-idle-log.XXXXXX")

cleanup()
{
	rm -f "$log_file"
	rmdir "$runtime_dir"
}
trap cleanup EXIT HUP INT TERM

chmod 700 "$runtime_dir"

set +e
XDG_RUNTIME_DIR=$runtime_dir timeout --kill-after=1s 3s weston \
	--no-config \
	--backend=headless \
	--renderer=pixman \
	--shell=kiosk \
	--modules="$module_path" \
	--idle-time=1 \
	--log="$log_file"
status=$?
set -e

if [ "$status" -ne 0 ] && [ "$status" -ne 124 ] && [ "$status" -ne 137 ]; then
	cat "$log_file" >&2
	exit "$status"
fi

if ! grep -q "weston-kiosk-idle: module loaded" "$log_file"; then
	cat "$log_file" >&2
	echo "module did not load" >&2
	exit 1
fi

if ! grep -q "weston-kiosk-idle: powering outputs off" "$log_file"; then
	cat "$log_file" >&2
	echo "idle callback did not fire" >&2
	exit 1
fi

echo "headless idle test passed"
