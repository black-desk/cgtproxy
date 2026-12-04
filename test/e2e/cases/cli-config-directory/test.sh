#!/bin/bash
# SPDX-FileCopyrightText: 2026 Chen Linxuan <me@black-desk.cn>
#
# SPDX-License-Identifier: MIT

unset CONFIGURATION_DIRECTORY CGTPROXY_PROFILE
export LOG_LEVEL=info

isolate_etc
mkdir /etc/cgtproxy

# Environment defaults append config.yaml, including paths containing spaces.
export CONFIGURATION_DIRECTORY="$CASE_WORK/config directory"
mkdir "$CONFIGURATION_DIRECTORY"
cp "$CASE_DIR/config.yaml" "$CONFIGURATION_DIRECTORY/config.yaml"
expect_exit 0 "$CGTPROXY_BIN" --help
grep -F -- "(default \"$CONFIGURATION_DIRECTORY/config.yaml\")" "$CASE_WORK/command.stdout"

# An invalid system file makes selecting the environment path observable.
printf 'version: 0\n' >/etc/cgtproxy/config.yaml
expect_exit 0 "$CGTPROXY_BIN" check config
expect_exit 0 "$CGTPROXY_BIN" check
in_group manager "$CGTPROXY_BIN" --log-file "$CASE_WORK/environment.log" &
# Consumed by rules_ready, stop_cgtproxy, and cleanup in common.sh.
# shellcheck disable=SC2034
cgtproxy_pid=$!
wait_until rules_ready
probe proxied tcp4 198.51.100.10:18080 origin direct
stop_cgtproxy
