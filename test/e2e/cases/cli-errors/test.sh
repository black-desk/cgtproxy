#!/bin/bash
# SPDX-FileCopyrightText: 2026 Chen Linxuan <me@black-desk.cn>
#
# SPDX-License-Identifier: MIT

unset CONFIGURATION_DIRECTORY CGTPROXY_PROFILE
export LOG_LEVEL=info

# Parser errors use status 1 and stderr, without starting the daemon.
for command in '' check 'check config' 'check permission'; do
	args=()
	if [[ -n $command ]]; then read -r -a args <<<"$command"; fi
	expect_exit 1 "$CGTPROXY_BIN" "${args[@]}" --no-such-flag
	grep -F -- 'unknown flag: --no-such-flag' "$CASE_WORK/command.stderr"
	for flag in --config --log-file --cpu-profile --block-profile; do
		expect_exit 1 "$CGTPROXY_BIN" "${args[@]}" "$flag"
		grep -F -- "flag needs an argument: $flag" "$CASE_WORK/command.stderr"
	done
done
expect_exit 1 "$CGTPROXY_BIN" no-such-command
grep -F -- 'unknown command "no-such-command"' "$CASE_WORK/command.stderr"
assert_network_cleanup
