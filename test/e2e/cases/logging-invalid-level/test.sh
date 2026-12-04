#!/bin/bash
# SPDX-FileCopyrightText: 2026 Chen Linxuan <me@black-desk.cn>
#
# SPDX-License-Identifier: MIT

for log_path in "" "$CASE_WORK/invalid-level.log"; do
	expect_exit 1 env LOG_LEVEL=invalid "$CGTPROXY_BIN" --config "$CASE_DIR/config.yaml" \
		--log-file "$log_path" check config
	grep -q 'invalid LOG_LEVEL' "$CASE_WORK/command.stderr"
done
