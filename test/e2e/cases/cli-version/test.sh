#!/bin/bash
# SPDX-FileCopyrightText: 2026 Chen Linxuan <me@black-desk.cn>
#
# SPDX-License-Identifier: MIT

unset CONFIGURATION_DIRECTORY CGTPROXY_PROFILE
export LOG_LEVEL=info

expect_exit 0 env LOG_LEVEL=invalid "$CGTPROXY_BIN" -c "$CASE_WORK/missing.yaml" --version
grep -Ex 'cgtproxy version .+' "$CASE_WORK/command.stdout"
[[ $(wc -l <"$CASE_WORK/command.stdout") == 1 && ! -s $CASE_WORK/command.stderr ]]
cp "$CASE_WORK/command.stdout" "$CASE_WORK/version.stdout"
expect_exit 0 "$CGTPROXY_BIN" -v
cmp "$CASE_WORK/version.stdout" "$CASE_WORK/command.stdout"
[[ ! -s $CASE_WORK/command.stderr ]]
