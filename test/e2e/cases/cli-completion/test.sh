#!/bin/bash
# SPDX-FileCopyrightText: 2026 Chen Linxuan <me@black-desk.cn>
#
# SPDX-License-Identifier: MIT

unset CONFIGURATION_DIRECTORY CGTPROXY_PROFILE
export LOG_LEVEL=info

for shell in bash zsh fish powershell; do
	expect_exit 0 "$CGTPROXY_BIN" completion "$shell"
	[[ ! -s $CASE_WORK/command.stderr ]]
done
