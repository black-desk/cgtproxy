#!/bin/bash
# SPDX-FileCopyrightText: 2026 Chen Linxuan <me@black-desk.cn>
#
# SPDX-License-Identifier: MIT

unset CONFIGURATION_DIRECTORY CGTPROXY_PROFILE
export LOG_LEVEL=info

# Both supported termination signals return status 0 and clean network state.
for signal in INT TERM; do
	in_group manager "$CGTPROXY_BIN" -c "$CASE_DIR/config.yaml" \
		--log-file "$CASE_WORK/$signal.log" &
	cgtproxy_pid=$!
	wait_until rules_ready
	probe proxied tcp4 198.51.100.10:18080 origin direct
	kill -"$signal" "$cgtproxy_pid"
	wait "$cgtproxy_pid"
	# Consumed by the runner's final stop_cgtproxy and cleanup in common.sh.
	# shellcheck disable=SC2034
	cgtproxy_pid=
	assert_network_cleanup
done
