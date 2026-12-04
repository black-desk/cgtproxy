#!/bin/bash
# SPDX-FileCopyrightText: 2026 Chen Linxuan <me@black-desk.cn>
#
# SPDX-License-Identifier: MIT

unset CONFIGURATION_DIRECTORY CGTPROXY_PROFILE
export LOG_LEVEL=info

# Profile flags expand the process ID and write data on graceful shutdown.
CGTPROXY_PROFILE=cpu,block in_group manager "$CGTPROXY_BIN" \
	-c "$CASE_DIR/config.yaml" --log-file "$CASE_WORK/profiles.log" \
	--cpu-profile "$CASE_WORK/{{.PID}}.cpu" \
	--block-profile "$CASE_WORK/{{.PID}}.block" &
cgtproxy_pid=$!
wait_until rules_ready
probe proxied tcp4 198.51.100.10:18080 origin direct
profile_pid=$cgtproxy_pid
stop_cgtproxy
[[ -s $CASE_WORK/$profile_pid.cpu && -s $CASE_WORK/$profile_pid.block ]]
