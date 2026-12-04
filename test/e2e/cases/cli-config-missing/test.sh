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
cp "$CASE_DIR/config.yaml" "$CONFIGURATION_DIRECTORY/config.yaml"

# A missing explicit file must fail, despite valid environment and system files.
for flag in --config -c; do
	expect_exit 1 "$CGTPROXY_BIN" "$flag" "$CASE_WORK/explicit-missing.yaml" \
		--log-file "$CASE_WORK/missing-explicit.log"
	grep -F -- "$CASE_WORK/explicit-missing.yaml" "$CASE_WORK/command.stderr"
done
assert_network_cleanup
