#!/bin/bash
# SPDX-FileCopyrightText: 2026 Chen Linxuan <me@black-desk.cn>
#
# SPDX-License-Identifier: MIT

unset CONFIGURATION_DIRECTORY CGTPROXY_PROFILE
export LOG_LEVEL=info

isolate_etc
mkdir /etc/cgtproxy

# Unset and empty CONFIGURATION_DIRECTORY select the system configuration path.
for directory in unset empty; do
	if [[ $directory == empty ]]; then export CONFIGURATION_DIRECTORY=; fi
	expect_exit 0 "$CGTPROXY_BIN" --help
	grep -F -- '(default "/etc/cgtproxy/config.yaml")' "$CASE_WORK/command.stdout"
	expect_exit 1 "$CGTPROXY_BIN" check config
	grep -F -- 'read configuration from /etc/cgtproxy/config.yaml' "$CASE_WORK/command.stderr"
done
unset CONFIGURATION_DIRECTORY

# A system configuration file is used by checks and the root command.
cp "$CASE_DIR/config.yaml" /etc/cgtproxy/config.yaml
expect_exit 0 "$CGTPROXY_BIN" check config
expect_exit 0 "$CGTPROXY_BIN" check
in_group manager "$CGTPROXY_BIN" --log-file "$CASE_WORK/system.log" &
# Consumed by rules_ready, stop_cgtproxy, and cleanup in common.sh.
# shellcheck disable=SC2034
cgtproxy_pid=$!
wait_until rules_ready
ip route show table 31300 | grep 'local default dev lo'
stop_cgtproxy
