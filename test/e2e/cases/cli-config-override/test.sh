#!/bin/bash
# SPDX-FileCopyrightText: 2026 Chen Linxuan <me@black-desk.cn>
#
# SPDX-License-Identifier: MIT

unset CONFIGURATION_DIRECTORY CGTPROXY_PROFILE
export LOG_LEVEL=info

isolate_etc
mkdir /etc/cgtproxy
cp "$CASE_DIR/config.yaml" /etc/cgtproxy/config.yaml
export CONFIGURATION_DIRECTORY="$CASE_WORK/config directory"
mkdir "$CONFIGURATION_DIRECTORY"

# Explicit --config and -c override an environment path with no config file.
for flag in --config -c; do
	expect_exit 0 "$CGTPROXY_BIN" check config "$flag" "$CASE_DIR/config.yaml"
	in_group manager "$CGTPROXY_BIN" "$flag" "$CASE_DIR/config.yaml" \
		--log-file "$CASE_WORK/override.log" &
	# Consumed by rules_ready, stop_cgtproxy, and cleanup in common.sh.
	# shellcheck disable=SC2034
	cgtproxy_pid=$!
	wait_until rules_ready
	stop_cgtproxy
done
