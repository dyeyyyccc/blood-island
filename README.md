# Island

A Dynamic Island-style overlay for a MacBook, written in [Blood](https://blood-lang.org). A solid black pill sits at the top centre of the screen, lines up with the notch when the display has one, and expands on hover.

## Install the Mac app

Download the disk image from the [latest GitHub release](https://github.com/dyeyyyccc/blood-island/releases/latest). Open it, drag **Blood Island.app** to **Applications**, eject the image, and open the installed app. The app runs on Apple silicon with macOS 15 or later. Each macOS user plays music in their own Music app and uses their own AI tools. The disk image includes a getting-started guide for alerts and login launch.

In **0.1.4**, first launch opens setup. Reopen it from **Settings → Set up…**. Sign in with Music and installed AI tools, enable Claude Code or Codex hooks, and choose launch at login. Codex requires a separate trust decision in the setup panel. Missing tools have installation guides. Building the DMG requires Swift 6.2 or later and fetches the pinned SwiftTerm dependency.

## Build from source

### What you need

- A Mac with Apple silicon and macOS 15 or later
- Xcode Command Line Tools (`xcode-select --install`)
- Blood 0.0.26

## Install Blood

```sh
curl -fsSL https://blood-lang.org/install.sh -o /tmp/blood-install.sh
sh /tmp/blood-install.sh --version 0.0.26
export PATH="$HOME/.blood/bin:$PATH"
blood --version
```

## Get the source

```sh
git clone https://github.com/dyeyyyccc/blood-island.git
cd blood-island
```

## Build and run

From the project directory:

```sh
export PATH="$HOME/.blood/bin:$PATH"
blood test
blood build
./island
```

The pill appears at the top of the screen, joined to the notch when the display has one. Hover it to expand. The open island shows one page at a time: **Music**, **Timer**, or **Usage**. Move the pointer away to collapse it.

To package a release build from the checkout:

```sh
macos/package.sh "$PWD/Blood-Island-arm64.dmg"
```

The packager ad-hoc signs local builds. Set `SIGNING_IDENTITY` to a Developer ID Application identity for distribution signing. Notarization is a separate release step.

## Screenshots

The pictures below use invented sample data from `--demo-sample` and `--demo-alert`. They are not a real Music library, a real focus session, or real AI usage. The open pages show the small **Demo** label. `screenshots/music-closed.png` is the real empty Music page, with no sample data.

![Closed pill with sample music artwork and bars](screenshots/closed.png)

![Sample music page with invented artwork and a long title](screenshots/music.png)

![Sample timer page at 25 minutes](screenshots/timer.png)

![Sample timer page after a short session finished](screenshots/timer-done.png)

![Sample usage page with three invented tools](screenshots/usage.png)

![Sample approval alert hanging under the closed pill](screenshots/alert-hang.png)

![Sample approval alert taking over the open island](screenshots/alert.png)

![Sample finished alert taking over the open island](screenshots/finished.png)

![Music page when Music is closed](screenshots/music-closed.png)

To open it already expanded:

```sh
./island --demo-expanded
```

Developer sample data is off unless you ask for it. `--demo-sample` draws invented music, three usage rows, and a small **Demo** label. Real scans never fall back to that sample. Add `--demo-alert approval`, `--demo-alert input`, or `--demo-alert done` to show one invented alert:

```sh
./island --demo-sample
./island --demo-alert approval
```

To run a short focus timer, for example 8 seconds:

```sh
./island --focus-seconds 8
```

Only one Island can run at a time. A second launch prints `Island is already running` and exits.

## Quit

The overlay never takes keyboard focus, so Command-Q does not reach it. Hover the pill, click **Settings**, then **Quit**. Right-clicking the pill opens the same menu. You can also stop it from Terminal:

```sh
pkill -x island
```

## Permissions

The first time Island asks Music what is playing, macOS shows an Automation prompt: **Island wants to control Music**. Choose **OK**. If you choose **Don't Allow**, the expanded view says automation was denied. You can change that later in **System Settings → Privacy & Security → Automation**.

Island does not launch Music. If Music is closed, it says so.

Accessibility permission is not required to use the pill. Screen recording tools used by developers are separate.

## Focus timer

The default is 25 minutes. Open the **Timer** tab for the draining ring, **15m** / **25m** / **50m**, one **Start** or **Pause** button, and **Reset**. Presets do not change a running timer. While the timer is running, paused, or finished, the collapsed pill shows the countdown. After a restart, a timer that was running comes back paused.

## Apple Music

When Music is playing or paused and the timer is idle, the collapsed pill shows mini artwork and moving bars. The bars settle into a line on pause. The **Music** tab shows large artwork, title, artist, a thin progress bar, and previous, play/pause, and next. If Music's scripting interface returns artwork, Island uses it. Otherwise it draws a neutral placeholder. A track with no artist shows the title alone. If Music is closed or stopped, the page says so.

## AI usage

The **Usage** tab shows today's usage for installed tools only: Claude Code, Codex, Cursor, Gemini CLI, and OpenCode. Missing tools stay hidden. If none are installed, the page says so. Meters compare those tools with each other. They are not a quota.

Island only reads local files those tools already wrote. It does not read login tokens, cookies, or the keychain, and it does not call private APIs.

| Tool | What it reads | If it cannot |
| --- | --- | --- |
| Claude Code | `~/.claude/projects/**/*.jsonl` (`CLAUDE_CONFIG_DIR` if set). Counts each assistant `message.usage` once per `message.id`. | Says **not installed** when neither the CLI nor that folder is present. |
| Codex | `~/.codex/sessions` and `archived_sessions` (`CODEX_HOME` if set), including `.jsonl.zst`. Prefers `token_usage_record`, deduped by `response_id`. A lone lifetime snapshot is not treated as today's usage. | Same installed check. |
| Gemini CLI | `~/.gemini/tmp/*/chats/session-*.jsonl` and legacy `.json` (`GEMINI_CLI_HOME` if set). Skips messages with no `tokens` object. | Same installed check. |
| OpenCode | `~/.local/share/opencode/opencode.db` (`XDG_DATA_HOME` or `OPENCODE_DB` if set). Sums per-message `tokens` for today. | **unavailable** if the database has no readable per-message token rows. |
| Cursor | Install check only. Current Cursor builds do not keep reliable token counts on disk. | **unavailable**. An official route is the usage export on [cursor.com/dashboard](https://cursor.com/dashboard), or a Team Admin API key for `POST /teams/filtered-usage-events`. |

A tool that is missing, or whose usage cannot be read, is labelled that way. Island does not fill in an estimate.

## AI alerts

Alerts are off until you install them. Island never edits Claude Code or Codex settings on its own.

Island uses each tool's official hooks, not guesses from session logs:

- Claude Code: `Stop` when a turn finishes, `PermissionRequest` when it is about to ask for approval, and `Notification` for `permission_prompt`, `idle_prompt`, `elicitation_dialog`, `elicitation_url_dialog`, and `agent_needs_input`. Claude Code documents `permission_prompt` as firing only after the prompt has waited about six seconds. `PermissionRequest` is the immediate approval signal. `idle_prompt` fires about 60 seconds after a finished turn if you have not typed.
- Codex: `Stop` when a turn finishes, and `PermissionRequest` when it is about to ask for approval. Codex `notify` only reports `agent-turn-complete`, so Island does not use it. Codex hooks do not document a separate "waiting for typed input" event, so Island cannot report that reliably.

The hook reads the event, keeps only the tool name, the project folder name, and what happened, and exits immediately if Island is not running. It prints `{}` and never approves, denies, or types into the tool. Prompts, commands, and message text are not stored or shown.

From the project directory, after `blood build`:

```sh
./island --alerts-setup
```

That prints the exact change and does not edit anything. To apply it:

```sh
./island --alerts-setup --yes
```

Setup backs up `~/.claude/settings.json` to `settings.json.island-backup` and `~/.codex/hooks.json` to `hooks.json.island-backup` when those files already exist. Existing hooks stay in place. Codex will ask you to trust the new hooks. Open Codex and run `/hooks`.

To remove only Island's hooks:

```sh
./island --alerts-remove --yes
```

When an alert arrives, the pill opens with the tool, the project folder, and what happened, then closes itself. A needs-you alert drips a red blob under the island. An approval or input request stays until you dismiss it, the session ends, or that session finishes the turn. Open **Settings**, or right-click the pill, to mute alerts. Reduce Motion snaps the shape and skips the drip, burst, and slides.

## Motion

The pill uses Snappy motion: critically damped, about 0.3 seconds, with no overshoot. Contents stagger in, and tab changes slide. If macOS **Reduce Motion** is on, the shape snaps and the contents crossfade. Blood 0.0.26 does not report that preference on macOS, so Island reads `com.apple.universalaccess reduceMotion`.

## Tests

```sh
blood test
```

Timer, layout, animation, Music parsing, and usage parsers run against synthetic fixtures in `fixtures/`. Those files are invented samples, not real sessions.
