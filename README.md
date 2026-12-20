# Weilliptic Receipts — Cursor Plugin for Windows

AI code provenance on [WeilChain](https://console.weilliptic.ai/dashboard). Every AI-generated code change is cryptographically receipted and persisted on-chain for audit, compliance, and knowledge reuse. This is the Windows build; on macOS use [`cursor-receipts-plugin`](https://github.com/weilliptic-public/cursor-receipts-plugin).

## Install

In PowerShell:

```powershell
git clone https://github.com/weilliptic-public/cursor-receipts-plugin-windows.git "$env:USERPROFILE\.weilliptic\cursor-receipts-plugin-windows"
```
```powershell
powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\.weilliptic\cursor-receipts-plugin-windows\install.ps1"
```

`-ExecutionPolicy Bypass` lets this one script run; Windows blocks scripts by default. The installer merges the hooks into `%USERPROFILE%\.cursor\hooks.json`, Cursor's **machine-global** hook config, so they apply to every project you open. Other hooks in that file are kept, and re-running the installer replaces only the entries it added. The previous file is kept as `hooks.json.receipts-backup`. (Cursor has no plugin marketplace; this installer and the `hooks.json` entries are the whole mechanism.)

Cursor reloads `hooks.json` on save; start a new Agent chat. Keep the cloned folder: the hooks run from it.

## Prerequisites

- Windows 10 or 11, x64
- Cursor
- [Git for Windows](https://git-scm.com/download/win)
- Your Weilliptic wallet, exported from the browser extension as `wallet.wc`

The hooks find the wallet in your **Downloads** folder (`C:\Users\<you>\Downloads\wallet.wc`, or wherever Downloads has been moved, for example into OneDrive). To keep it somewhere else, set `WEILLIPTIC_ACCOUNT_FILE` once, then restart Cursor:

```powershell
[Environment]::SetEnvironmentVariable("WEILLIPTIC_ACCOUNT_FILE", "C:\path\to\wallet.wc", "User")
```

## Update

Close Cursor first (Windows can't replace a running `.exe`), then:

```powershell
git -C "$env:USERPROFILE\.weilliptic\cursor-receipts-plugin-windows" pull
```

## Remove

```powershell
powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\.weilliptic\cursor-receipts-plugin-windows\uninstall.ps1"
```

This removes only these hooks from `hooks.json`. Then delete the folder.

## What It Does

Every time you use Cursor's **Agent mode** (not Ask/Chat — that's read-only and never triggers these hooks) to write or edit a file:

1. **preToolUse** — checks your token balance (blocks if exhausted)
2. **postToolUse** — builds a TraceRecord, uploads it to cloud storage, posts the receipt hash on-chain
3. **stop** — debits tokens using the real usage Cursor reports for the completed turn
4. **git commit** — consolidates all receipts under the commit hash on-chain

Hook output and errors: **View → Output**, then **Hooks** in the drop-down.

## Viewing Receipts

Open the [Weilliptic block explorer](https://console.weilliptic.ai/dashboard) or the [Codensics](https://codensics.weilliptic.ai) dashboard to view receipted changes and token usage.

## Hooks

| Event | Purpose |
|---|---|
| sessionStart | Install the git hooks (`post-commit`, `reference-transaction`) for the current project |
| beforeSubmitPrompt | Cache the prompt for later linkage |
| preToolUse | Balance gating (free-tier cap / org token balance) |
| postToolUse | Receipt creation (TraceRecord → cloud storage → on-chain) |
| stop | Collect receipts, debit tokens from the turn's real usage |
| sessionEnd | Currently a no-op |

`bin\SHA256SUMS.txt` lists the SHA-256 of every `.exe`.

## Known limitation: model name under Auto

If Cursor's model selector is set to Auto, receipts and token debits show the name Cursor reports for Auto (`auto-smart` on Windows) instead of the model that actually ran. Pin a specific model to get accurate per-model attribution and billing.

## License

Proprietary — Copyright (c) Weilliptic Inc. All rights reserved.
