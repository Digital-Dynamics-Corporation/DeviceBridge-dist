# DeviceBridge

Connect your own machine (laptop, workstation, server) so the agent can use its tools —
a real terminal, file access, image reading — securely, wherever the machine runs, even
behind NAT with no public IP.

The source repo (`DeviceBridge`) is private; this repo holds only the audited, secret-free,
cosign-signed agent binaries published by its CI.

---

## Install

macOS / Linux:

```sh
curl -fsSL https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist/releases/latest/download/install.sh | sh
```

macOS / Linux with Homebrew:

```sh
brew tap digital-dynamics-corporation/devicebridge https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist
brew trust --formula digital-dynamics-corporation/devicebridge/devicebridge-agent
brew install devicebridge-agent
```

`brew trust` exists from Homebrew 5.1.15; on an older Homebrew skip that line.

Windows (PowerShell):

```powershell
irm https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist/releases/latest/download/install.ps1 | iex
```

Installs `devicebridge-agent` (macOS/Linux: `/usr/local/bin`; Windows: `%LOCALAPPDATA%\Programs`,
added to your user PATH). Both verify the SHA256; both verify the cosign signature too if
`cosign` is installed. macOS/Linux (arm64 + amd64) and Windows (amd64).

Check the version:

```sh
devicebridge-agent version
```

---

## Get started

One command — it logs you in once in your browser, then keeps the connection up:

```sh
devicebridge-agent up --gateway https://gw.vectoropus.ai
```

What happens:

1. It prints a URL + a short code. Open the URL, enter the code, log in (once).
2. It generates a device identity (an Ed25519 key, stored under `~/.devicebridge/`) and
   registers this machine to **you**.
3. The tunnel comes up and the machine's tools appear in your chat, named after the host
   (e.g. `MyLaptop__bash`, `MyLaptop__list_dir`).

Leave it running (it holds the tunnel + refreshes your session automatically).

To keep it running across reboots, install it as a service — run the interactive sign-in above
once first, then:

```sh
devicebridge-agent service install --gateway https://gw.vectoropus.ai --roots "$HOME"
```

`service print` shows the unit or plist it would write, without writing it. Add `--exec` for the
shell tools, `--remote-control` for screen and input, `--run-as <user>` to run as someone other
than you, and `--hardened` for systemd sandboxing directives (not combinable with `--exec`).

> ⚠️ **`service install` has no flag for SSH.** The generated unit carries `HOME`,
> `DEVICEBRIDGE_EXEC`, `DEVICEBRIDGE_REMOTE_CONTROL` and `DEVICEBRIDGE_AUDIT_LOG` and nothing
> else, so enabling SSH means adding `DEVICEBRIDGE_SSH` to the unit yourself — and re-running
> `service install` regenerates the unit and **drops that edit**. Put it in a systemd drop-in
> (`systemctl edit devicebridge-agent`) rather than the unit body if you want it to survive.

### Enable the terminal (exec)

By default the device is **read-only** (`read_file`, `list_dir`, `read_image`). To let the
agent run shell commands, opt in explicitly:

```sh
DEVICEBRIDGE_EXEC=1 devicebridge-agent up --gateway https://gw.vectoropus.ai
```

This turns on `bash`, `bash_output`, `kill_bash`. Relaunch **without** `DEVICEBRIDGE_EXEC=1`
to revoke the shell instantly. Every command is audit-logged to `~/.devicebridge/audit.log`.

> ⚠️ With exec on and no sandbox, the agent runs commands **as you, unrestricted**. To wrap
> them, set a sandbox command (below).

### Enable screensharing + remote control (macOS / Windows)

To let the agent **see your screen and move the mouse/keyboard** — take a screenshot, click,
and type — opt in explicitly:

```sh
DEVICEBRIDGE_REMOTE_CONTROL=1 devicebridge-agent up --gateway https://gw.vectoropus.ai
```

This turns on `take_screenshot`, `mouse_move`, `mouse_click`, `key_tap`, `type_text`. It's a
separate switch from `DEVICEBRIDGE_EXEC` — you can grant screen/input **without** a shell (or
combine both). Relaunch without the flag to revoke instantly.

> **macOS:** the first time, grant your terminal app **Screen Recording** *and* **Accessibility**
> in **System Settings → Privacy & Security** — otherwise screenshots come back black and
> mouse/keyboard input silently does nothing. **Windows:** works out of the box.
> **Linux desktop** is not supported yet (the tools simply don't appear).

> ⚠️ This is full view + control of your machine. Only enable it on a device you're actively
> supervising.

### Enable SSH from a sandbox (new in v0.4.0)

The agent can serve SSH to an agent sandbox — `ssh`, `scp`, `sftp` and `rsync` straight to this
machine — over the same tunnel. No new port opens: the SSH protocol rides a CONNECT through the
relay into an SSH server inside the agent process.

It is **off unless you ask for it**, and you choose which capabilities to grant:

```sh
DEVICEBRIDGE_SSH=sftp devicebridge-agent up --gateway https://gw.vectoropus.ai
```

| Capability | Grants |
|---|---|
| `sftp` | File transfer. **Reads** are confined to `DEVICEBRIDGE_ROOTS`. **Writes** are refused entirely unless you also set `DEVICEBRIDGE_SSH_INBOX`, and then only inside that one directory. |
| `exec` | Run a single command. |
| `shell` | An interactive session. |
| `forward-local` | The client may open a TCP connection **to any address this machine can reach**, including its own loopback and any private network it is on. |

Combine with commas: `DEVICEBRIDGE_SSH=sftp,exec`. Relaunch without the variable to revoke
instantly. An SSH host key is generated on first use at `~/.devicebridge/ssh_host_ed25519.key`;
the gateway pins it, so there is no trust-on-first-use step to get wrong.

Enabling `sftp` with an empty `DEVICEBRIDGE_ROOTS` is refused at startup rather than serving
your whole filesystem.

> ⚠️ **`exec` and `shell` run as the user running the agent, and are NOT confined by
> `DEVICEBRIDGE_ROOTS`** — that setting bounds the file tools and `sftp` only. If you run the
> agent as root, an SSH session is a root session with the run of the machine. `DEVICEBRIDGE_SSH`
> is a separate switch from `DEVICEBRIDGE_EXEC`: SSH `exec` works even with `DEVICEBRIDGE_EXEC`
> unset, so the read-only default above does not apply to it. Use `DEVICEBRIDGE_EXEC_SANDBOX`
> (see Options) to wrap sessions, and prefer running the agent as a dedicated user.

> ⚠️ **`forward-local` has no destination allowlist.** On a machine attached to a private
> network or VPN, granting it makes this machine a general-purpose relay into everything it can
> reach. Grant it only when you need it.

Each session is bounded by a short-lived grant: a per-session time limit, an idle timeout, a
concurrent-session cap, and immediate teardown if the device is revoked. Session opens, commands,
sftp opens and forward targets are recorded in `~/.devicebridge/audit.log`.

---

## Options

| Flag / env | Default | What it does |
|---|---|---|
| `--gateway <url>` | *(required)* | The DeviceBridge gateway. |
| `--name <name>` | hostname | Display name → also the tool prefix (`<name>__bash`). |
| `DEVICEBRIDGE_EXEC=1` | off | Enable the shell tools (read-only otherwise). |
| `DEVICEBRIDGE_EXEC_SANDBOX="…"` | *(none)* | Wrap every command, e.g. `sandbox-exec -f profile.sb` (macOS), `bwrap …` (Linux), or `sudo -u dbagent` (dedicated user). |
| `DEVICEBRIDGE_REMOTE_CONTROL=1` | off | Enable screen + input tools (`take_screenshot`, `mouse_*`, `key_tap`, `type_text`). macOS/Windows only; needs macOS Screen Recording + Accessibility. |
| `DEVICEBRIDGE_SSH="sftp,exec,…"` | off | Enable SSH and pick capabilities: `sftp`, `exec`, `shell`, `forward-local`. See above. |
| `DEVICEBRIDGE_SSH_INBOX=<dir>` | *(none)* | The one directory SSH `sftp` may write to. Unset means sftp is read-only. |
| `DEVICEBRIDGE_SSH_MAX_SESSIONS=<n>` | `4` | Concurrent SSH sessions allowed on this device. |
| `DEVICEBRIDGE_SSH_IDLE_TIMEOUT=<dur>` | `5m` | Close an SSH session after this long with no traffic. |
| `DEVICEBRIDGE_SSH_HOST_KEY=<path>` | `~/.devicebridge/ssh_host_ed25519.key` | SSH host key; generated on first use. |
| `--key-path <path>` | `~/.devicebridge/device.key` | Device identity key. |
| `--token-store <path>` | `~/.devicebridge/token.json` | Saved login session. |

`DEVICEBRIDGE_ROOTS` bounds the file tools and SSH `sftp`. It does **not** bound `bash` or SSH
`exec`/`shell`.

### Running from the environment instead of `up`

`devicebridge-agent up --gateway <url>` is the supported path and needs nothing else — it
derives its auth issuer from the gateway URL you pass.

If instead you configure the agent entirely from environment variables, note that since v0.3.5
**`DEVICEBRIDGE_MCP_AUTH_ISSUER` is required and the agent refuses to start without it.** It
used to fall back to a weaker host-header check, which behind the relay meant an unauthenticated
MCP server. There is no auth-off path any more. If an agent that used to start now exits with
`missing required config`, this is why — set the variable to your gateway URL.

---

## Reset / re-onboard

State lives in `~/.devicebridge/`:

- `token.json` — your saved login session (auto-refreshed).
- `device.key` — this machine's identity (determines its device id).

**Re-login only** (session expired / want a fresh login), same machine identity:

```sh
rm -f ~/.devicebridge/token.json
devicebridge-agent up --gateway https://gw.vectoropus.ai
```

**Full reset** — brand-new device identity (a new id; the old row is left behind and reaped
automatically):

```sh
rm -f ~/.devicebridge/token.json ~/.devicebridge/device.key
devicebridge-agent up --gateway https://gw.vectoropus.ai
```

**Remove a device** from your account: delete it in the app's **Settings → Devices** (trash
icon), then stop the agent on the machine. A removed device id can't re-register.

---

## Update

Re-run the installer — it always fetches the latest release:

```sh
curl -fsSL https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist/releases/latest/download/install.sh | sh
```

```powershell
irm https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist/releases/latest/download/install.ps1 | iex
```

Pin or roll back to a specific version:

```sh
curl -fsSL https://…/releases/latest/download/install.sh | sh -s -- --version v0.4.0
```

```powershell
irm https://…/releases/latest/download/install.ps1 -OutFile install.ps1
.\install.ps1 -Version v0.4.0
```

After updating, restart the agent (Ctrl-C, then `up` again).

---

## Security notices

Each release's notes describe what it contained; this is the short version of what matters for
deciding whether to upgrade.

| Affected | Fixed in | What |
|---|---|---|
| **v0.3.4 and earlier** | **v0.3.5** | A device could serve its MCP server **unauthenticated** when `DEVICEBRIDGE_MCP_AUTH_ISSUER` was unset — behind the relay vhost that is a public MCP server including `bash`. Also, device tokens carried **every** scope rather than the tool being invoked, so a `read_file` call held a token that also authorized `bash`. **Upgrade.** |

Upgrading past v0.3.5 makes `DEVICEBRIDGE_MCP_AUTH_ISSUER` mandatory for environment-configured
agents — see [Running from the environment](#running-from-the-environment-instead-of-up). Agents
started with `devicebridge-agent up --gateway <url>` are unaffected.

If you are on anything older than v0.4.0, go straight to v0.4.0 — it carries every fix above.

---

## Verify (supply chain)

Every release ships `SHA256SUMS`, `SHA256SUMS.sig`, and `SHA256SUMS.pem` (Sigstore keyless
signatures) plus a CycloneDX SBOM.

```sh
cosign verify-blob SHA256SUMS \
  --signature SHA256SUMS.sig --certificate SHA256SUMS.pem \
  --certificate-identity-regexp 'https://github.com/Digital-Dynamics-Corporation/DeviceBridge/.*' \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com
```

Expect `Verified OK`. The two `--certificate-*` flags are required — cosign v2 refuses keyless
verification without them, so omitting them gives you an error about identity, not a signature
failure. Then check your binary against the verified list:

```sh
sha256sum -c SHA256SUMS --ignore-missing
```

`install.sh` does both automatically when `cosign` is on your PATH. Without cosign it verifies
the checksum only and says so — install cosign first if you want the signature checked too.

---

## Troubleshooting

- **`up` asks for a code but the browser login errors** — make sure you're on the latest
  version (`devicebridge-agent version`); re-install if not.
- **Tools don't appear in chat** — the agent connects to devices when you send a message;
  send one (e.g. "list files in my home dir on my mac"). Confirm the device shows **online**
  in Settings → Devices.
- **`connect to server error` in the agent log** — the tunnel can't reach the relay; check
  your network / that the gateway URL is correct.
- **Won't run on macOS ("unidentified developer")** — the pilot binary isn't notarized;
  `xattr -d com.apple.quarantine $(which devicebridge-agent)` (the installer does this for you).
- **Windows SmartScreen warning on the exe** — the binary isn't Authenticode-signed yet;
  the installer clears Mark-of-the-Web (`Unblock-File`) so it runs without the prompt, but
  a full signed-installer build is still on the roadmap.
- **Screenshots come back black / clicks and typing do nothing (macOS)** — grant your terminal
  app **Screen Recording** *and* **Accessibility** in System Settings → Privacy & Security, then
  relaunch. Remote-control tools also only appear with `DEVICEBRIDGE_REMOTE_CONTROL=1` set, on
  macOS/Windows (not Linux).
- **This is not a VPN** — it makes one outbound connection + a loopback listener; it does not
  touch your routing, DNS, or existing VPNs.