# NoLock

A one-click macOS utility that prevents your screen from locking, sleeping, or activating the screensaver — even when your system is managed by an MDM profile that grays out the lock screen settings.

## The Problem

On corporate/managed Macs, the "Require password after screen saver" setting is often enforced by an MDM profile and **cannot be changed** (the option is grayed out in System Settings). This means your screen locks after a few minutes of inactivity, interrupting your workflow.

## The Solution

NoLock works around this by keeping the display awake using macOS's built-in `caffeinate` mechanism. If the screen never turns off, the lock screen is never triggered — regardless of MDM policy.

## How It Works

- **Click once** → Enables lock prevention (screen stays awake indefinitely)
- **Click again** → Disables lock prevention (normal lock behavior resumes)
- Each click shows a macOS notification confirming the current state
- Uses `/usr/bin/caffeinate -d -i -s` under the hood (a built-in macOS tool, no hacks)

### What the flags do:

| Flag | Effect |
|------|--------|
| `-d` | Prevents the display from sleeping |
| `-i` | Prevents the system from idle sleeping |
| `-s` | Prevents the system from sleeping (even with lid closed on power) |

## When to Use

- Your Mac is managed by a corporate MDM profile that locks the screen and you **cannot** change the setting
- You're giving a presentation or demo and don't want the screen to lock
- You're running a long process and need to keep the screen visible
- You're monitoring something and need the display always on

## When NOT to Use

- In public/shared spaces where screen lock is important for security
- When leaving your laptop unattended
- On battery power for extended periods (display staying on drains battery faster)

## Installation

### One-line install (recommended)

```bash
curl -fsSL https://raw.githubusercontent.com/jackieju/no-lock-screen/main/install.sh | bash
```

This will:
1. Create `NoLock.app` in `/Applications/`
2. Automatically add it to your Dock
3. Show a notification confirming installation

### Manual install

```bash
git clone https://github.com/jackieju/no-lock-screen.git
cd no-lock-screen
./install.sh
```

## Uninstallation

```bash
curl -fsSL https://raw.githubusercontent.com/jackieju/no-lock-screen/main/uninstall.sh | bash
```

Or manually:
```bash
rm -rf /Applications/NoLock.app
# Then remove from Dock manually (right-click → Options → Remove from Dock)
```

## Requirements

- macOS 12 (Monterey) or later
- No dependencies — uses only built-in macOS tools (`caffeinate`, `osascript`)

## How It Bypasses MDM Lock Settings

It doesn't actually bypass or disable the lock screen policy. Instead, it prevents the **trigger condition** — the display turning off — from ever occurring. The MDM policy says "lock when screen turns off," but if the screen never turns off, the lock is never triggered.

This is:
- ✅ Not a security vulnerability exploit
- ✅ Not modifying system files or policies
- ✅ Using Apple's own built-in tool (`caffeinate`)
- ✅ Completely reversible (click again to disable)

## License

MIT
