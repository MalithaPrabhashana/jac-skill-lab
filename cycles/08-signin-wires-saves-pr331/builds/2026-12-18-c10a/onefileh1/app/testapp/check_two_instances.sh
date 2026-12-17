#!/bin/bash
# Two instances of the demo app run at once on this machine. They must share
# one rate limit, and each must read the other's uploads. Starts both on
# ports 10000 and 10001, runs the checks, and stops the two processes it
# started, by their process ids. Exits 0 only when every check holds.
#
#   NEOJAC=/path/to/neojac ./check_two_instances.sh
set -u

HERE="$(cd "$(dirname "$0")" && pwd)"
NEOJAC="${NEOJAC:-neojac}"
PORT_A=10000
PORT_B=10001
WORK="$(mktemp -d "${TMPDIR:-/tmp}/demo-check.XXXXXX")"
SHARED="$WORK/shared.db"
PID_A=""
PID_B=""
FAILED=0

stop_instances() {
    for pid in "$PID_A" "$PID_B"; do
        if [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null; then
            kill "$pid" 2>/dev/null
            wait "$pid" 2>/dev/null
        fi
    done
}
trap stop_instances EXIT

expect() { # name, got, want
    if [ "$2" = "$3" ]; then
        echo "ok    $1"
    else
        echo "FAIL  $1: got '$2', want '$3'"
        FAILED=1
    fi
}

status() { # curl arguments; prints the HTTP status only
    curl -s -o /dev/null -w '%{http_code}' "$@"
}

wait_listening() { # log file, pid
    for _ in $(seq 1 60); do
        grep -q '^listening on' "$1" && return 0
        kill -0 "$2" 2>/dev/null || return 1
        sleep 0.5
    done
    return 1
}

# begin, write and finish a text file on the instance at $1; sets ID and SIZE.
upload_text() { # port, text
    local port="$1" text="$2" src="$WORK/src-$1.txt" begun
    printf '%s' "$text" > "$src"
    SIZE=$(wc -c < "$src" | tr -d ' ')
    begun=$(curl -s -X POST "http://127.0.0.1:$port/__jac/files?for=demo/api/upload" \
        -H 'content-type: application/json' -d "{\"size\": $SIZE, \"ctype\": \"text/plain\"}")
    ID=$(echo "$begun" | jq -r '.data.id')
    curl -s -X POST "http://127.0.0.1:$port/__jac/files/$ID?for=demo/api/upload&at=0" \
        --data-binary @"$src" > /dev/null
    curl -s -X POST "http://127.0.0.1:$port/__jac/files/$ID/done?for=demo/api/upload" > /dev/null
}

# Reads the file ID of SIZE bytes back through the download endpoint on the
# instance at port $1, and prints its text.
download_via_call() { # port
    local doc="{\"id\": \"$ID\", \"size\": $SIZE, \"ctype\": \"text/plain\"}"
    curl -s -X POST "http://127.0.0.1:$1/__jac/call/demo/api/download" \
        -H 'content-type: application/json' -d "{\"args\": {\"doc\": $doc}}" | jq -j '.data'
}

cd "$HERE" || exit 1
if ! "$NEOJAC" build demo -o "$WORK/demo" > "$WORK/build.log" 2>&1; then
    cat "$WORK/build.log"
    echo "FAIL  the demo app did not build"
    exit 1
fi

# The two instances share one file for both plugins, and each keeps its own
# graph in its own data directory.
export JAC_LIMITS_PATH="$SHARED" JAC_FILES_PATH="$SHARED"
JAC_DEMO_LISTEN="127.0.0.1:$PORT_A" JAC_DEMO_DATA="$WORK/a" "$WORK/demo" > "$WORK/a.log" 2>&1 &
PID_A=$!
JAC_DEMO_LISTEN="127.0.0.1:$PORT_B" JAC_DEMO_DATA="$WORK/b" "$WORK/demo" > "$WORK/b.log" 2>&1 &
PID_B=$!

if ! wait_listening "$WORK/a.log" "$PID_A"; then
    cat "$WORK/a.log"; echo "FAIL  instance A did not start"; exit 1
fi
if ! wait_listening "$WORK/b.log" "$PID_B"; then
    cat "$WORK/b.log"; echo "FAIL  instance B did not start"; exit 1
fi
echo "both instances listening: A on $PORT_A (pid $PID_A), B on $PORT_B (pid $PID_B)"

# The limit is three pings a minute from this machine. Both instances count
# into the one shared window, so the fourth ping is refused on either.
PING="/__jac/call/demo/api/ping"
expect "A: ping 1 is allowed" "$(status -X POST "http://127.0.0.1:$PORT_A$PING")" 200
expect "A: ping 2 is allowed" "$(status -X POST "http://127.0.0.1:$PORT_A$PING")" 200
expect "B: ping 3 is allowed, counted with A's" "$(status -X POST "http://127.0.0.1:$PORT_B$PING")" 200
expect "A: ping 4 is refused" "$(status -X POST "http://127.0.0.1:$PORT_A$PING")" 429
expect "B: ping 5 is refused" "$(status -X POST "http://127.0.0.1:$PORT_B$PING")" 429

# A file uploaded to A is read back by B, both through the download endpoint
# and through the file route a page reads from.
upload_text "$PORT_A" "written by A, read by B"
expect "A: the upload was kept under its id" "$(status "http://127.0.0.1:$PORT_A/__jac/files/$ID")" 200
expect "B: the download endpoint reads A's file" "$(download_via_call "$PORT_B")" "written by A, read by B"
expect "B: the file route serves A's bytes" \
    "$(curl -s "http://127.0.0.1:$PORT_B/__jac/files/$ID")" "written by A, read by B"

# And the other way: B's upload is read back by A.
upload_text "$PORT_B" "written by B, read by A"
expect "A: the download endpoint reads B's file" "$(download_via_call "$PORT_A")" "written by B, read by A"

# A file begun on B and not finished is not whole, so A does not serve it.
begun=$(curl -s -X POST "http://127.0.0.1:$PORT_B/__jac/files?for=demo/api/upload" \
    -H 'content-type: application/json' -d '{"size": 10, "ctype": "text/plain"}')
PARTIAL=$(echo "$begun" | jq -r '.data.id')
curl -s -X POST "http://127.0.0.1:$PORT_B/__jac/files/$PARTIAL?for=demo/api/upload&at=0" \
    --data-binary 'half' > /dev/null
expect "A: a file begun on B and not finished is not served" \
    "$(status "http://127.0.0.1:$PORT_A/__jac/files/$PARTIAL")" 404

if [ "$FAILED" -eq 0 ]; then
    echo "all checks passed"
    rm -rf "$WORK"
    exit 0
fi
echo "some checks failed; the instances' logs and the files are in $WORK"
exit 1
