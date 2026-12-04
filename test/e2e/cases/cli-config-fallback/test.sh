#!/bin/bash
# SPDX-FileCopyrightText: 2026 Chen Linxuan <me@black-desk.cn>
#
# SPDX-License-Identifier: MIT

unset CONFIGURATION_DIRECTORY CGTPROXY_PROFILE
export LOG_LEVEL=info

isolate_etc
mkdir /etc/cgtproxy

# check config rejects a missing system file; the root command uses built-in config.
expect_exit 1 "$CGTPROXY_BIN" check config
in_group manager "$CGTPROXY_BIN" --log-file "$CASE_WORK/fallback.log" &
# Consumed by rules_ready, stop_cgtproxy, and cleanup in common.sh.
# shellcheck disable=SC2034
cgtproxy_pid=$!
wait_until rules_ready
grep -F 'using the default configuration' "$CASE_WORK/fallback.log"
probe proxied tcp4 198.51.100.10:18080 origin direct
stop_cgtproxy
[[ -z $(ip route show table 300 2>/dev/null) && -z $(ip -6 route show table 300 2>/dev/null) ]]
if {
	ip rule show
	ip -6 rule show
} | grep -q 'lookup 300'; then
	echo 'Default configuration left policy rules behind' >&2
	exit 1
fi
