#!/bin/bash
# SPDX-FileCopyrightText: 2026 Chen Linxuan <me@black-desk.cn>
#
# SPDX-License-Identifier: MIT

unset CONFIGURATION_DIRECTORY CGTPROXY_PROFILE
export LOG_LEVEL=info

# --config and -c work before, between, and after the check config subcommands.
for flag in --config -c; do
	expect_exit 0 "$CGTPROXY_BIN" "$flag" "$CASE_DIR/config.yaml" check config
	expect_exit 0 "$CGTPROXY_BIN" check "$flag" "$CASE_DIR/config.yaml" config
	expect_exit 0 "$CGTPROXY_BIN" check config "$flag" "$CASE_DIR/config.yaml"
done
