# Reference

Facts about Blood Island: pages, notices, flags, files and permissions. To learn the app, start with [Getting started](getting-started.md).

## Pages

| Page | What it shows | Controls |
| --- | --- | --- |
| Home | Current track, date, battery, focus timer, AI tokens today | Music controls, start or pause the timer, open Usage |
| Music | Artwork, title, artist, seek bar, lyrics if you turn them on | Shuffle, previous, play or pause, next, favourite, lyrics. Click or drag the seek bar to move through the song. |
| Timer | Draining ring, countdown, sessions finished today | 5, 15, 25 and 50 minute presets, start or pause, reset, +5 min, breaks |
| Usage | Tokens today, the last seven days, one bar for each tool | None |
| Settings | Keep awake state, alert state | Keep awake for 1, 4 or 8 hours or with no limit, stop, mute alerts, Set up…, Quit |

## Closed pill

The pill shows one thing at a time. The first match in this list wins:

1. A tool that needs you, or a tool that finished.
2. A timer that is running, paused or done.
3. Music that is playing or paused.
4. A battery at 20% or lower, when the charger is not connected.
5. A laptop mark, while your Mac is kept awake.

## Notices

The closed pill drops down for about three seconds when:

- a new song starts
- the charger is connected or removed
- a focus session or a break ends
- keep awake starts or ends

An open island or an alert cancels the notice.

## Timer

- The default focus session is 25 minutes.
- **+5 min** stops adding time at 99 minutes.
- A 5 or 15 minute break is offered when a focus session ends. After the break, the timer goes back to your focus length.
- A timer that was running when the app closed comes back paused.

## Keep awake

Your Mac does not sleep while this is on, also with the lid closed and on battery. Sleep comes back when:

- you choose **Stop**
- the time you chose ends
- the battery reaches 20% without a charger
- Blood Island quits or crashes, or your Mac shuts down normally

After a sudden power loss, the setting can stay on. Blood Island checks at launch, and **Stop** then asks for your password.

## Lyrics

- The lyrics come from [lrclib.net](https://lrclib.net), a free public database. No account is needed.
- Blood Island sends the song title, artist and length, and only while lyrics are on and the Music page is open.
- Lyrics are not saved on your Mac.
- Only lyrics with timing are shown. If none match the song, the page says **No lyrics for this song**.

## AI usage

Blood Island reads local files that the tools already wrote. It does not read login tokens, cookies or the keychain, and it does not call private APIs.

| Tool | What it reads | If it cannot |
| --- | --- | --- |
| Claude Code | `~/.claude/projects/**/*.jsonl` (`CLAUDE_CONFIG_DIR` if set). Counts each assistant `message.usage` once per `message.id`. | Says **not installed** when neither the CLI nor that folder is present. |
| Codex | `~/.codex/sessions` and `archived_sessions` (`CODEX_HOME` if set), including `.jsonl.zst`. Prefers `token_usage_record`, deduped by `response_id`. A lone lifetime snapshot is not treated as today's usage. | Same installed check. |
| Gemini CLI | `~/.gemini/tmp/*/chats/session-*.jsonl` and legacy `.json` (`GEMINI_CLI_HOME` if set). Skips messages with no `tokens` object. | Same installed check. |
| OpenCode | `~/.local/share/opencode/opencode.db` (`XDG_DATA_HOME` or `OPENCODE_DB` if set). Sums per-message `tokens` for today. | **unavailable** if the database has no readable per-message token rows. |
| Cursor | Install check only. Current Cursor builds do not keep reliable token counts on disk. | **unavailable**. An official route is the usage export on [cursor.com/dashboard](https://cursor.com/dashboard), or a Team Admin API key for `POST /teams/filtered-usage-events`. |

- A tool that is not installed stays hidden.
- A tool that cannot be read is labelled. Blood Island does not estimate.
- The bars compare the tools with each other. They are not a quota.
- The chart shows seven days, with today on the right.

## Alert events

| Tool | Event | Meaning |
| --- | --- | --- |
| Claude Code | `Stop` | A turn finished |
| Claude Code | `PermissionRequest` | It is about to ask for approval |
| Claude Code | `Notification` for `permission_prompt`, `elicitation_dialog`, `elicitation_url_dialog`, `agent_needs_input` | It waits for you |
| Codex | `Stop` | A turn finished |
| Codex | `PermissionRequest` | It is about to ask for approval |

Codex has no documented event for "waiting for typed input", so Blood Island cannot report it.

## Command-line flags

Run these with the `island` binary that `blood build` creates.

| Flag | Result |
| --- | --- |
| `--demo-expanded` | Opens the island and keeps it open |
| `--demo-sample` | Shows invented sample data and a **Demo** label |
| `--demo-tab home\|music\|timer\|usage\|settings\|lyrics` | Opens on that page |
| `--demo-alert approval\|input\|done` | Shows one invented alert |
| `--demo-peek track\|power\|focus` | Holds one closed-pill notice. Use it with `--demo-sample`. |
| `--focus-seconds N` | Sets a short focus session |
| `--alerts-setup` | Prints the hook changes. Add `--yes` to apply them. |
| `--alerts-remove --yes` | Removes only the Blood Island hooks |

Only one copy can run at a time. A second one prints `Island is already running` and exits.

## Files

Blood Island keeps its files in `~/Library/Application Support/Island`.

| File | Contents |
| --- | --- |
| `timer.state` | Timer phase and time left |
| `focus.log` | Sessions and minutes finished today |
| `usage.week` | Token totals for the last six finished days |
| `alerts/` | Alert events that wait to be shown |
| `alerts.mute` | Present when alerts are muted |
| `lyrics.on` | Present when lyrics are on |

## Permissions

| Permission | Why |
| --- | --- |
| Automation → Music | To show and control the current track |
| Administrator password | To keep your Mac awake with the lid closed. Asked once for each session. |

Accessibility and Screen Recording are not required. Blood Island does not start Music.
