#!/usr/bin/env bash

# Copyright (c) 2021-2026 community-scripts ORG
# Author: unixtensor
# License: MIT | https://github.com/community-scripts/ProxmoxVE/raw/main/LICENSE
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
msg_ok "Created User claude"

prompt="${var_claude_user_sudo:-}"
[[ -n "$prompt" ]] || read -r -p "${TAB3}Add user claude to the sudo group? <y/N> " prompt || true
if [[ "${prompt,,}" =~ ^(y|yes|true)$ ]]; then
  msg_info "Adding User claude to the sudo group"
  usermod -aG sudo claude
  msg_ok "Added User claude to the sudo group"
  # passwd asks for the password itself. A mistyped password gets another try instead
  # of failing the install, and with no terminal (an unattended install) it is skipped.
  password_set=no
  for _ in 1 2 3; do
    [[ -t 0 ]] || break
    if passwd claude; then
      password_set=yes
      break
    fi
  done
  if [[ "$password_set" == yes ]]; then
    msg_ok "Set Password for User claude"
  fi
fi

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
