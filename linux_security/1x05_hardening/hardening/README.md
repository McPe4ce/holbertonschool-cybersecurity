# harden.sh: STIG-2024 Bastion Hardening Framework

A modular, idempotent Bash tool that hardens an **Ubuntu 22.04** bastion host
against the internal **STIG-2024** security baseline and writes an audit report
that states whether the host is compliant.

Each rule is implemented as a small function in a module under `lib/`. All
settings live in one config file. Every action is logged as structured JSON.
The script can be run any number of times: a second run changes nothing and
still reports `PASS`.

---

## Table of Contents

- [Features](#features)
- [Project Structure](#project-structure)
- [Requirements](#requirements)
- [Quick Start](#quick-start)
- [Configuration](#configuration)
- [STIG-2024 Rule Coverage](#stig-2024-rule-coverage)
- [How It Works](#how-it-works)
- [Logging](#logging)
- [Audit Report](#audit-report)
- [Idempotency](#idempotency)
- [Safety Measures](#safety-measures)
- [Testing](#testing)
- [Known Limitations](#known-limitations)
- [Author](#author)

---

## Features

- **Modular design**: one library per domain (`system`, `network`, `ssh`, `identity`), with function names prefixed by their module.
- **Single source of truth**: every path, port and threshold comes from `config/harden.cfg`.
- **Idempotent edits**: a shared `set_config` helper replaces an existing (or commented-out) key in place and only appends it when it is missing, so lines are never duplicated.
- **Safe SSH changes**: `sshd_config` is backed up once, validated with `sshd -t`, and rolled back automatically if the new config is invalid.
- **Structured logging**: JSON lines with UTC timestamps in `/var/log/hardening.log`.
- **Audit report**: a human-readable summary that ends with `COMPLIANCE STATUS: PASS` or `FAIL (N errors)`.
- **No `set -e`**: each command's return code is checked explicitly, so one failed rule is logged and the remaining rules still run.

---

## Project Structure

```
hardening/
├── harden.sh            # Entry point: root check, config loading, log(), set_config(), report, main()
├── config/
│   └── harden.cfg       # All tunable settings (ports, paths, packages, password policy)
├── lib/
│   ├── system.sh        # H-01..H-03: updates, package removal, package installation
│   ├── network.sh       # N-01..N-03: firewall policy, kernel network parameters
│   ├── ssh.sh           # S-01..S-02: SSH daemon hardening with validation and rollback
│   └── identity.sh      # I-01..I-04: password policy, faillock, user cleanup, root lock
└── README.md
```

---

## Requirements

| Requirement   | Details                                                   |
|---------------|-----------------------------------------------------------|
| OS            | Ubuntu 22.04 LTS (Debian-based systems with `apt`/`dpkg`) |
| Shell         | Bash 4+                                                   |
| Privileges    | Must be run as `root` (via `sudo`)                        |
| Tools used    | `apt-get`, `dpkg-query`, `sysctl`, `sshd`, `systemctl`/`service`, `passwd`, `userdel`, `getent` |

---

## Quick Start

```bash
git clone <repo-url>
cd linux_security/1x05_hardening/hardening

# 1. Review and adjust the settings
nano config/harden.cfg

# 2. Run the hardening (as root)
sudo ./harden.sh

# 3. Read the results
cat audit_report.txt
sudo tail -n 20 /var/log/hardening.log
```

> **Warning:** this script changes the SSH port to `2222`, disables password
> authentication and locks the root password. Before running it on a remote
> machine, make sure you have an SSH key installed for a sudo user, and keep a
> second root session open until you have confirmed that you can log in again.

---

## Configuration

All settings are in `config/harden.cfg`, which `harden.sh` sources at startup.

| Variable            | Default                              | Purpose                                               |
|---------------------|--------------------------------------|-------------------------------------------------------|
| `SSH_PORT`          | `2222`                               | SSH listening port, also opened in the firewall       |
| `ALLOW_HTTP`        | `yes`                                | Open `HTTP_PORT` in the firewall policy               |
| `ALLOW_HTTPS`       | `yes`                                | Open `HTTPS_PORT` in the firewall policy              |
| `HTTP_PORT`         | `80`                                 | HTTP port                                             |
| `HTTPS_PORT`        | `443`                                | HTTPS port                                            |
| `ALLOWED_SSH_USERS` | `""`                                 | Space-separated `AllowUsers` list (skipped if empty); these users are also protected from deletion |
| `PASS_MIN_LEN`      | `12`                                 | Minimum password length (`login.defs` and `pam_pwquality`) |
| `PASS_MAX_DAYS`     | `90`                                 | Maximum password age                                  |
| `FAIL_LOCK_ATTEMPTS`| `5`                                  | Failed logins allowed before lockout (`faillock`)     |
| `PACKAGES_INSTALL`  | `auditd fail2ban libpam-pwquality`   | Packages that must be present                         |
| `PACKAGES_REMOVE`   | `telnet ftp netcat-traditional`      | Insecure packages that must be purged                 |
| `FIREWALL_RULES`    | `/etc/hardening/firewall.rules`      | Generated firewall policy file                        |
| `SSHD_CONFIG`       | `/etc/ssh/sshd_config`               | SSH daemon config                                     |
| `SYSCTL_CONFIG`     | `/etc/sysctl.conf`                   | Kernel parameters file                                |
| `LOGIN_DEFS`        | `/etc/login.defs`                    | Password aging and length defaults                    |
| `FAILLOCK_CONF`     | `/etc/security/faillock.conf`        | Account lockout config                                |
| `PAM_PASSWORD`      | `/etc/pam.d/common-password`         | PAM password stack                                    |
| `LOG_FILE`          | `/var/log/hardening.log`             | JSON log output                                       |
| `REPORT_FILE`       | `audit_report.txt`                   | Audit report (relative to the current directory)      |

---

## STIG-2024 Rule Coverage

### System (`lib/system.sh`)

| Rule | Function              | What it does |
|------|-----------------------|--------------|
| H-01 | `system_update`       | `apt-get update` then a non-interactive `apt-get upgrade` that keeps existing config files (`--force-confold`) |
| H-02 | `system_remove_bloat` | Purges every package in `PACKAGES_REMOVE` that is installed |
| H-03 | `system_install`      | Installs every package in `PACKAGES_INSTALL` that is missing |

### Network (`lib/network.sh`)

| Rule      | Function           | What it does |
|-----------|--------------------|--------------|
| N-01/N-02 | `network_firewall` | Writes a default-deny inbound / allow outbound policy to `FIREWALL_RULES`, allowing TCP on the SSH port and, if enabled, HTTP/HTTPS |
| N-03      | `network_kernel`   | Sets `net.ipv4.ip_forward=0` and `net.ipv4.icmp_echo_ignore_all=1` in `sysctl.conf`, then applies them with `sysctl -p` |

### SSH (`lib/ssh.sh`)

| Rule      | Function     | What it does |
|-----------|--------------|--------------|
| S-01/S-02 | `ssh_harden` | Sets `Port 2222`, `PasswordAuthentication no`, `PubkeyAuthentication yes`, `PermitRootLogin no` and an optional `AllowUsers` list, validates the result with `sshd -t`, then reloads the service |

### Identity (`lib/identity.sh`)

| Rule | Function                                        | What it does |
|------|-------------------------------------------------|--------------|
| I-01 | `identity_passwd_policy`, `identity_pamwquality` | Sets `PASS_MAX_DAYS` / `PASS_MIN_LEN` in `login.defs` and enforces complexity in PAM: `pam_pwquality.so retry=3 minlen=12 ucredit=-1 lcredit=-1 dcredit=-1 ocredit=-1` |
| I-02 | `identity_faillock`                             | Sets `deny = 5` in `faillock.conf` |
| I-03 | `identity_delusers`                             | Deletes (with home directory) every account with UID > 1000 that is not in the `sudo`/`wheel` groups, except `nobody`, the invoking `$SUDO_USER` and `ALLOWED_SSH_USERS` |
| I-04 | `identity_root_lock`                            | Locks the root password with `passwd -l root` and checks that `passwd -S root` reports `L` |

---

## How It Works

```
harden.sh
 ├─ 1. Check that it runs as root (EUID 0), otherwise exit 1
 ├─ 2. Find its own directory and source config/harden.cfg
 ├─ 3. Define log() and set_config()
 ├─ 4. Source lib/identity.sh, network.sh, ssh.sh, system.sh
 └─ 5. main()
       ├─ system_update → system_remove_bloat → system_install
       ├─ network_firewall → network_kernel
       ├─ ssh_harden
       ├─ identity_faillock → identity_passwd_policy → identity_delusers
       ├─ identity_root_lock → identity_pamwquality
       └─ report_generate
```

Packages are handled first so that `libpam-pwquality` is installed before its
PAM line is edited.

### The `set_config` helper

```bash
set_config KEY VALUE FILE [SEPARATOR]   # SEPARATOR defaults to "="
```

It matches `KEY` whether it is active or commented out
(`^[#[:space:]]*KEY[[:space:]=]`). If the key is found, the line is replaced with
`KEY<SEP>VALUE`; if not, it is appended. It returns `0` on success and `1` on
failure, and the caller logs the result. For example, Ubuntu's default
`#net.ipv4.ip_forward=1` becomes `net.ipv4.ip_forward=0` instead of being
duplicated.

---

## Logging

Every action is written to `LOG_FILE` as one JSON object per line:

```json
{"timestamp": "2026-12-11T14:02:31Z", "target": "SSH", "status": "[INFO]", "message": "Port was set to 2222"}
{"timestamp": "2026-12-11T14:02:31Z", "target": "SSH", "status": "[WARN]", "message": "SSH failed to reload, config is valid and applies at next sshd start"}
```

| Field       | Values                                   |
|-------------|------------------------------------------|
| `target`    | `SYS`, `NET`, `SSH`, `ID`                |
| `status`    | `[INFO]`, `[WARN]`, `[ERROR]`            |

- **INFO**: the rule was applied or was already compliant.
- **WARN**: a non-blocking problem; the control is still in place (for example, a service reload failed but the config is valid).
- **ERROR**: a rule could not be enforced. Each error is counted and makes the report `FAIL`.

---

## Audit Report

At the end of each run, `report_generate` overwrites `audit_report.txt` in the
current directory:

```
====================================
  STIG-2024 Hardening Audit Report
====================================
Date: Fri Dec 11 14:02:33 UTC 2026
Host: bastion-01

--- Actions ---
[INFO] SYS: Hardening framework initialized
[INFO] SYS: Repositories updated
[INFO] SYS: telnet was removed
...
[INFO] ID: Password quality line has been set

--- Summary ---
2 packages removed: telnet ftp
1 packages installed: fail2ban
Firewall allowed TCP ports: 2222 80 443
3 users removed: guest temp unknown

COMPLIANCE STATUS: PASS
```

The status is `PASS` when no `ERROR` was logged during the run, and
`FAIL (N errors)` otherwise.

---

## Idempotency

The script is designed to be run repeatedly with the same result:

- Packages are checked with `dpkg-query` before being installed or removed.
- Config keys are replaced in place by `set_config`, never appended twice.
- The `pam_pwquality` line is replaced as a whole and checked with an exact match.
- The firewall policy file is owned by the script and fully rewritten on every run.
- Backups (`*.bak`) are made only once, so the original file is preserved.

On a second run, nothing is changed, the summary shows `0` packages and users
changed, and the report still says `PASS`.

---

## Safety Measures

| Risk                                  | Mitigation |
|---------------------------------------|------------|
| Broken `sshd_config` locks you out    | One-time backup to `sshd_config.bak`, validated with `sshd -t` and restored automatically on failure |
| Broken PAM stack                      | One-time backup to `common-password.bak`; the `pam_pwquality` line is only edited in place, never appended, so the PAM module order is kept. If the line is missing, the step stops with an ERROR |
| Deleting the operator's own account   | `$SUDO_USER`, `nobody`, `ALLOWED_SSH_USERS` and all `sudo`/`wheel` members are excluded |
| Locking out every SSH user            | `AllowUsers` is only written when `ALLOWED_SSH_USERS` is set |
| Interactive prompts during upgrade    | `DEBIAN_FRONTEND=noninteractive` and `--force-confold` |
| Running without privileges            | Exits immediately unless `EUID` is 0 |

---

## Testing

Recommended procedure in a disposable **Ubuntu 22.04 VM** (not on your workstation):

```bash
# Check the syntax of every file
for f in harden.sh lib/*.sh; do bash -n "$f" && echo "OK $f"; done

# First run: applies the changes
sudo ./harden.sh
md5sum /etc/ssh/sshd_config /etc/sysctl.conf /etc/login.defs \
       /etc/security/faillock.conf /etc/pam.d/common-password \
       /etc/hardening/firewall.rules > run1.md5

# Second run: must change nothing
sudo ./harden.sh
md5sum -c run1.md5          # every file must be OK

# Check the live state
sudo sshd -T | grep -Ei '^(port|passwordauthentication|pubkeyauthentication|permitrootlogin)'
sysctl net.ipv4.ip_forward net.ipv4.icmp_echo_ignore_all
sudo passwd -S root         # second field must be L
grep 'COMPLIANCE STATUS' audit_report.txt
```

---

## Known Limitations

- **Firewall policy only**: `network_firewall` writes a policy file (`/etc/hardening/firewall.rules`). It does not load rules into `ufw`/`nftables` itself.
- **Faillock config only**: `deny` is set in `faillock.conf`, but `pam_faillock` is not added to `common-auth`, because a wrong module order there can lock out `sudo`.
- **`sshd_config.d` drop-ins**: Ubuntu includes `/etc/ssh/sshd_config.d/*.conf` first, and sshd keeps the first value it reads, so a file such as `50-cloud-init.conf` with `PasswordAuthentication yes` can override the main config. Check the effective values with `sshd -T`.
- **Containers without systemd**: `systemctl reload ssh` falls back to `service ssh reload`. If both fail, a `WARN` is logged and the new config applies the next time sshd starts.
- **Report verification**: the report is based on the return codes of the actions. It does not yet re-read the live state (`sshd -T`, `sysctl -n`) before printing `PASS`.

---

## Author

**Mcpe4ce**, Holberton School, Cybersecurity track, *Linux Security*, project `1x05_hardening`.
