#!/bin/bash
# SPDX-FileCopyrightText: 2026 Chen Linxuan <me@black-desk.cn>
#
# SPDX-License-Identifier: MIT

unset CONFIGURATION_DIRECTORY CGTPROXY_PROFILE
export LOG_LEVEL=info

# The aggregate check must run both configuration and permission checks.
expect_exit 0 "$CGTPROXY_BIN" check -c "$CASE_DIR/config.yaml"
expect_exit 1 "$CGTPROXY_BIN" check -c "$CASE_WORK/missing.yaml"
grep -F -- "read configuration from $CASE_WORK/missing.yaml" "$CASE_WORK/command.stderr"
grep -F -- 'https://github.com/black-desk/cgtproxy/tree/master/docs' "$CASE_WORK/command.stderr"
expect_exit 1 setpriv --bounding-set=-net_admin "$CGTPROXY_BIN" \
	-c "$CASE_DIR/config.yaml" check
grep -F -- 'CAP_NET_ADMIN is required' "$CASE_WORK/command.stderr"
