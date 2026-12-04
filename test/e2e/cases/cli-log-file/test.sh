#!/bin/bash
# SPDX-FileCopyrightText: 2026 Chen Linxuan <me@black-desk.cn>
#
# SPDX-License-Identifier: MIT

unset CONFIGURATION_DIRECTORY CGTPROXY_PROFILE
export LOG_LEVEL=info

# --log-file works before, between, and after the check config subcommands.
expect_exit 0 "$CGTPROXY_BIN" --log-file "$CASE_WORK/before.log" \
	-c "$CASE_DIR/config.yaml" check config
[[ -f $CASE_WORK/before.log && $(stat -c %a "$CASE_WORK/before.log") == 600 ]]
expect_exit 0 "$CGTPROXY_BIN" check --log-file "$CASE_WORK/between.log" \
	-c "$CASE_DIR/config.yaml" config
[[ -f $CASE_WORK/between.log && $(stat -c %a "$CASE_WORK/between.log") == 600 ]]
expect_exit 0 "$CGTPROXY_BIN" check config --log-file "$CASE_WORK/after.log" \
	-c "$CASE_DIR/config.yaml"
[[ -f $CASE_WORK/after.log && $(stat -c %a "$CASE_WORK/after.log") == 600 ]]

start_cgtproxy
probe proxied tcp4 198.51.100.10:18080 origin direct
stop_cgtproxy
[[ -s $CASE_WORK/cgtproxy.log && $(stat -c %a "$CASE_WORK/cgtproxy.log") == 600 ]]
