#!/usr/bin/env bash

# Copyright (c) 2021-2026 community-scripts ORG
# Author: YourName (YourGitHubUsername)
# License: MIT | https://github.com/community-scripts/DevScripts/raw/main/LICENSE
# Source: https://github.com/anthropics/claude-code

source /dev/stdin <<<"$FUNCTIONS_FILE_PATH"
color
verb_ip6
catch_errors
setting_up_container
network_check
update_os

msg_info "Installing Dependencies"
$STD apt install -y git
msg_ok "Installed Dependencies"

msg_info "Creating User claude"
useradd --shell /bin/bash --create-home claude
install -d -o claude -g claude /home/claude/Projects
msg_ok "Created User claude"

msg_info "Setting up Claude Code Repository"
setup_deb822_repo \
  "claude-code" \
  "https://downloads.claude.ai/keys/claude-code.asc" \
  "https://downloads.claude.ai/claude-code/apt/stable" \
  "stable" \
  "main"
verify_gpg_fingerprint "/etc/apt/keyrings/claude-code.gpg" "31DDDE24DDFAB679F42D7BD2BAA929FF1A7ECACE"
msg_ok "Set up Claude Code Repository"

msg_info "Installing Claude Code"
$STD apt install -y claude-code
msg_ok "Installed Claude Code"

motd_ssh
customize
cleanup_lxc
