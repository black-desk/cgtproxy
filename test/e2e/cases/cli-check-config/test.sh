#!/bin/bash
# SPDX-FileCopyrightText: 2026 Chen Linxuan <me@black-desk.cn>
#
# SPDX-License-Identifier: MIT

unset CONFIGURATION_DIRECTORY CGTPROXY_PROFILE
export LOG_LEVEL=info

expect_exit 0 "$CGTPROXY_BIN" check config -c "$CASE_DIR/config.yaml"
# Configuration checking does not require CAP_NET_ADMIN.
expect_exit 0 setpriv --bounding-set=-net_admin "$CGTPROXY_BIN" \
	-c "$CASE_DIR/config.yaml" check config
expect_exit 1 "$CGTPROXY_BIN" check config -c "$CASE_WORK/missing.yaml"
grep -F -- "read configuration from $CASE_WORK/missing.yaml" "$CASE_WORK/command.stderr"
grep -F -- 'https://github.com/black-desk/cgtproxy/tree/master/docs' "$CASE_WORK/command.stderr"
