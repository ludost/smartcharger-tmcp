#!/usr/bin/env bash
#
# run_glove_controller.sh
# -----------------------
# Full dual-loop controller pipeline under the
# POSIX Terminal-based Modular Control Pipeline (TMCPL).
#
# Modules follow naming rule:
#   tmcp-<category>-<function>.js
#
# Upper loop: tactile / sensor feedback
# Lower loop: trajectory + actuation
#
# This script is line-buffered end-to-end (Section 1.5 constraints).

set -euo pipefail


export PATH=$PATH:$PWD/node_modules/.bin

if ! ` which tmcp-source-file.js &> /dev/null` ; then
  >&2 echo "ERROR: Run this script from the project root: scripts/$(basename "$0")"
  exit 1
fi

# Switch to MessagePack support:
#export TMCP_IN_PROTOCOL=msgpack
#export TMCP_OUT_PROTOCOL=msgpack
#export TMCP_VERBOSE=true
#export TMCP_VERBOSE_LOG_LEVEL=info

TEMPDIR=$(mktemp -d)
#mkfifo "$TEMPDIR/commands.fifo"

ctrl_c() {
#  rm -f "$TEMPDIR/commands.fifo"
  rmdir "$TEMPDIR"
}
trap ctrl_c INT


mkdir -p output
[ -p output/mode.fifo ]            || mkfifo output/mode.fifo


tmcp-source-dsmr.js        sc_confs/conf-read-smartmeter.json \
  | tmcp-sink-influxdb.js  sc_confs/conf-write-influxdb.json
