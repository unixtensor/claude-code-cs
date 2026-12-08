# claude-code: Proxmox VE LXC script

A [community-scripts](https://community-scripts.org) style script that creates a Debian 13 LXC container on Proxmox VE and installs [Claude Code](https://claude.com/product/claude-code), Anthropic's agentic coding tool, from Anthropic's official apt repository.

> **Produced by Claude Code.** The scripts were written by Claude Code itself (Claude Opus 5.5, max effort) on 2026-12-08. In other words, Claude Code wrote the script that installs Claude Code.

## What it creates

| Setting | Value |
| --- | --- |
| OS | Debian 13 (trixie), unprivileged container |
| CPU | 1 core |
| RAM | 4096 MB |
| Swap | 512 MB (the Proxmox default; the script sets no swap value) |
| Disk | 10 GB |
| Hostname and container name | `claude-code` |

Inside the container, the install script:

1. Updates Debian and installs `git`.
2. Creates the user `claude` (`useradd --shell /bin/bash --create-home claude`) and the folder `/home/claude/Projects`.
3. Adds Anthropic's signed apt repository (`stable` channel) and checks the signing key's fingerprint, `31DD DE24 DDFA B679 F42D 7BD2 BAA9 29FF 1A7E CACE`, before installing anything from it.
4. Installs the `claude-code` package, which provides `/usr/bin/claude`.

The install script itself asks nothing. You sign in the first time you start `claude`.

## Files

| File | Runs on | Purpose |
| --- | --- | --- |
| `ct/claude-code.sh` | Proxmox host | Creates the container, runs the install script, and handles updates. |
| `install/claude-code-install.sh` | Inside the container | Creates the user, adds the repository and installs Claude Code. |
| `json/claude-code.json` | (not run) | Metadata for the community-scripts website. |

Both scripts load the shared engine from [community-scripts/core](https://github.com/community-scripts/core) when they run.

## Usage

Copy this folder to the Proxmox VE host, then run as root from the directory that contains it:

```bash
bash claude-code/ct/claude-code.sh
```

Run this way, the engine uses the local `install/claude-code-install.sh`. To run the script from a fork or branch instead, tell the engine where the scripts live:

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/unixtensor/claude-code-cs/refs/heads/main/ct/claude-code.sh)"
```

The first start asks you to sign in with a Claude subscription or an Anthropic Console account.

If Claude Code's screen doesn't redraw after you resize your terminal, add `-P` to `su` (`su -P - claude -c ...`) so the session gets its own terminal.

## Updating

Claude Code installed from the apt package doesn't update itself. Inside the container, update it with apt:

```bash
apt update && apt full-upgrade
```

The container's `update` command runs the same update, but it downloads `ct/claude-code.sh` from the repository the container was built from (community-scripts/DevScripts by default), so it only works once the script is there.

## Release channel

The script uses Anthropic's `stable` channel, which runs about a week behind and skips releases with major regressions. To get every release as it ships, use `latest`:

- **Before installing:** in `install/claude-code-install.sh`, change both `stable` words in the `setup_deb822_repo` call to `latest`.
- **On an existing container:**

  ```bash
  sed -i 's#/apt/stable#/apt/latest#; s#^Suites: stable#Suites: latest#' /etc/apt/sources.list.d/claude-code.sources
  apt update && apt full-upgrade
  ```

## Notes

- **arm64:** Anthropic publishes arm64 packages, but the script hasn't been run on arm64. `var_arm64` is left unset, so on an arm64 host the engine asks before trying.

## License

MIT, like the community-scripts project (see the script headers).
