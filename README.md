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
devicebridge-agent up --gateway https://gw.vivekmalipatel.com
```

What happens:

1. It prints a URL + a short code. Open the URL, enter the code, log in (once).
2. It generates a device identity (an Ed25519 key, stored under `~/.devicebridge/`) and
   registers this machine to **you**.
3. The tunnel comes up and the machine's tools appear in your chat, named after the host
   (e.g. `MyLaptop__bash`, `MyLaptop__list_dir`).

Leave it running (it holds the tunnel + refreshes your session automatically). To run it as
a background service, use your OS service manager (`launchd` / `systemd`) — or just leave the
terminal open for now.

### Enable the terminal (exec)

By default the device is **read-only** (`read_file`, `list_dir`, `read_image`). To let the
agent run shell commands, opt in explicitly:

```sh
DEVICEBRIDGE_EXEC=1 devicebridge-agent up --gateway https://gw.vivekmalipatel.com
```

This turns on `bash`, `bash_output`, `kill_bash`. Relaunch **without** `DEVICEBRIDGE_EXEC=1`
to revoke the shell instantly. Every command is audit-logged to `~/.devicebridge/audit.log`.

> ⚠️ With exec on and no sandbox, the agent runs commands **as you, unrestricted**. To wrap
> them, set a sandbox command (below).

### Enable screensharing + remote control (macOS / Windows)

To let the agent **see your screen and move the mouse/keyboard** — take a screenshot, click,
and type — opt in explicitly:

```sh
DEVICEBRIDGE_REMOTE_CONTROL=1 devicebridge-agent up --gateway https://gw.vivekmalipatel.com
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

---

## Options

| Flag / env | Default | What it does |
|---|---|---|
| `--gateway <url>` | *(required)* | The DeviceBridge gateway. |
| `--name <name>` | hostname | Display name → also the tool prefix (`<name>__bash`). |
| `DEVICEBRIDGE_EXEC=1` | off | Enable the shell tools (read-only otherwise). |
| `DEVICEBRIDGE_EXEC_SANDBOX="…"` | *(none)* | Wrap every command, e.g. `sandbox-exec -f profile.sb` (macOS), `bwrap …` (Linux), or `sudo -u dbagent` (dedicated user). |
| `DEVICEBRIDGE_REMOTE_CONTROL=1` | off | Enable screen + input tools (`take_screenshot`, `mouse_*`, `key_tap`, `type_text`). macOS/Windows only; needs macOS Screen Recording + Accessibility. |
| `--key-path <path>` | `~/.devicebridge/device.key` | Device identity key. |
| `--token-store <path>` | `~/.devicebridge/token.json` | Saved login session. |

---

## Reset / re-onboard

State lives in `~/.devicebridge/`:

- `token.json` — your saved login session (auto-refreshed).
- `device.key` — this machine's identity (determines its device id).

**Re-login only** (session expired / want a fresh login), same machine identity:

```sh
rm -f ~/.devicebridge/token.json
devicebridge-agent up --gateway https://gw.vivekmalipatel.com
```

**Full reset** — brand-new device identity (a new id; the old row is left behind and reaped
automatically):

```sh
rm -f ~/.devicebridge/token.json ~/.devicebridge/device.key
devicebridge-agent up --gateway https://gw.vivekmalipatel.com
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
curl -fsSL https://…/releases/latest/download/install.sh | sh -s -- --version v0.2.2
```

```powershell
irm https://…/releases/latest/download/install.ps1 -OutFile install.ps1
.\install.ps1 -Version v0.2.2
```

After updating, restart the agent (Ctrl-C, then `up` again).

---

## Verify (supply chain)

Every release ships `SHA256SUMS`, `SHA256SUMS.sig`, and `SHA256SUMS.pem` (Sigstore keyless
signatures) plus a CycloneDX SBOM.

```sh
cosign verify-blob --certificate SHA256SUMS.pem --signature SHA256SUMS.sig SHA256SUMS
```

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