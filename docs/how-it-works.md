# How it works

This page explains why Blood Island behaves the way it does. You do not need it to use the app.

## The shape

The pill is solid black and joins the notch, so the two look like one object. On a display with no notch, the pill sits at the top centre. Its content stays clear of the camera.

The window is only as large as the black shape when the island is at rest. An invisible area would still catch clicks that belong to the app below. The window grows while the blood drip is showing, because the drip hangs below the pill.

## Motion

The island opens in about 0.3 seconds with no overshoot. Cards then arrive one after another, and totals count up. With **Reduce Motion** on, the shape snaps and the contents fade. Blood 0.0.26 does not report that setting on macOS, so Blood Island reads it from the system preferences.

## Alerts

Blood Island uses the official hooks of Claude Code and Codex. It does not guess from session logs.

The hook reads the event and keeps only these things:

- the tool name
- the project folder name
- the session id
- the path of the session log
- what happened

For a Claude Code approval, it also keeps the process ids of Claude and of the commands that already run. Prompts, commands and message text are not stored or shown. The hook prints `{}`. It never approves, denies or types into the tool, and it exits at once when Blood Island is not running.

### How an alert clears

An approval or input request stays until one of these happens:

- you answer it in the terminal
- you dismiss it
- the session ends
- the session finishes the turn

Blood Island sees an answer when the session log is next written. It checks only the time the log changed, not what the log says. For Claude Code, it also sees an approved command start, usually within a second. Other tools, and Codex commands, clear when they finish. If another command starts in the same Claude session, the alert can clear early.

Claude Code sends `permission_prompt` only after about six seconds, so `PermissionRequest` is the signal that arrives first. Blood Island ignores `idle_prompt`, because it repeats a finished turn about a minute later.

### The blood drip

The drop is a set of rendered frames in `macos/drip.bin`. Without that file, only the card shows.

## Keep awake

Only an administrator can stop a Mac from sleeping when the lid closes, so macOS asks for your password. Blood Island does not see it. The password starts one small loop that runs `pmset -a disablesleep 1`, waits, and then sets it back to 0.

The loop runs apart from the app. It checks every two seconds that the app is still running, so a crash cannot leave your Mac awake. Nothing is installed, and the loop ends with the session.

## Usage numbers

Each tool writes its logs differently, so each one has its own reader. The readers remove duplicates, because tools write the same message more than once. Finished days do not change, so they are read once and kept.

When a log cannot be read completely, the tool says **unavailable**. A wrong number is worse than no number.

## Code map

| Files | Job |
| --- | --- |
| `main.blood` | App state, messages, window, background jobs |
| `layout.blood`, `anim.blood`, `theme.blood` | Window geometry, motion, colours |
| `*_view.blood`, `chrome.blood`, `peek.blood` | Pages, tabs, closed-pill notices |
| `scan*.blood`, `usage*.blood`, `week.blood` | Reading and adding up AI usage |
| `alerts.blood`, `drip.blood` | Hooks, alert events, blood drip |
| `awake.blood` | Keeping the Mac awake |
| `music.blood`, `scan_music.blood` | Apple Music |
| `lyrics.blood`, `lyrics_view.blood` | Lyrics lookup, timing and display |
| `macos/` | App bundle, disk image and the setup app (Swift) |

Slow work, such as reading logs or asking Music, runs in a child process so the island never stalls.
