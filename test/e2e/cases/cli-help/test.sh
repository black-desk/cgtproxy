#!/bin/bash
# SPDX-FileCopyrightText: 2026 Chen Linxuan <me@black-desk.cn>
#
# SPDX-License-Identifier: MIT

unset CONFIGURATION_DIRECTORY CGTPROXY_PROFILE
export LOG_LEVEL=info

# Help must work without loading configuration or initializing logging.
for command in '' check 'check config' 'check permission'; do
	args=()
	if [[ -n $command ]]; then read -r -a args <<<"$command"; fi
	for flag in --help -h; do
		expect_exit 0 env LOG_LEVEL=invalid "$CGTPROXY_BIN" \
			-c "$CASE_WORK/missing.yaml" "${args[@]}" "$flag"
		grep -F -- "cgtproxy${command:+ $command} [flags]" "$CASE_WORK/command.stdout"
		for option in '-c, --config string' '--log-file string' '--cpu-profile string' '--block-profile string'; do
			grep -F -- "$option" "$CASE_WORK/command.stdout"
		done
		[[ ! -s $CASE_WORK/command.stderr ]]
	done
	expect_exit 0 "$CGTPROXY_BIN" help "${args[@]}"
	grep -F -- "cgtproxy${command:+ $command} [flags]" "$CASE_WORK/command.stdout"
done
expect_exit 0 "$CGTPROXY_BIN" check --help
grep -F -- 'config      ' "$CASE_WORK/command.stdout"
grep -F -- 'permission  ' "$CASE_WORK/command.stdout"
