#!/bin/bash
# SPDX-FileCopyrightText: 2026 Chen Linxuan <me@black-desk.cn>
#
# SPDX-License-Identifier: MIT

unset CONFIGURATION_DIRECTORY CGTPROXY_PROFILE
export LOG_LEVEL=info

# check permission does not read the configuration file or initialize a logger.
expect_exit 0 env LOG_LEVEL=invalid "$CGTPROXY_BIN" check permission -c "$CASE_WORK/missing.yaml"
expect_exit 1 setpriv --bounding-set=-net_admin "$CGTPROXY_BIN" \
	-c "$CASE_DIR/config.yaml" check permission
grep -F -- 'CAP_NET_ADMIN is required' "$CASE_WORK/command.stderr"
