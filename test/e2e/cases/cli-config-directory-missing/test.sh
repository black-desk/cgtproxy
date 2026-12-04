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

# Missing environment-selected config must fail even with a valid system file.
expect_exit 1 "$CGTPROXY_BIN" check config
grep -F -- "read configuration from $CONFIGURATION_DIRECTORY/config.yaml" "$CASE_WORK/command.stderr"
expect_exit 1 "$CGTPROXY_BIN" --log-file "$CASE_WORK/missing-environment.log"
grep -F -- "$CONFIGURATION_DIRECTORY/config.yaml" "$CASE_WORK/command.stderr"
assert_network_cleanup
