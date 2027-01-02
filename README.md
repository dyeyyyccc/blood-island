# Blood Island

A Dynamic Island for your MacBook. It sits on the notch and shows your music, focus timer, battery and AI usage. When Claude Code or Codex needs you, it bleeds.

Free, open source, and written in [Blood](https://blood-lang.org).

![Home page with music, date, battery, timer and AI usage](screenshots/home.png)

## Install

You need a Mac with Apple silicon and macOS 15 or later.

1. Download the [latest release](https://github.com/dyeyyyccc/blood-island/releases/latest).
2. Drag **Blood Island** to **Applications** and open it.
3. Hover the pill at the top of your screen.

The app is not notarized by Apple, so macOS can show a warning the first time. [Getting started](docs/getting-started.md) shows what to do.

## What it does

**Tells you when an AI tool needs you.** Claude Code or Codex asks for approval, and a drop of blood hangs from the notch. Answer in the terminal and it falls.

![A drop of blood above a card that says Claude Code needs you](screenshots/alert-hang.png)

**Controls Apple Music.** Play, skip, seek, shuffle and favourite. The colours come from the album cover. Turn on lyrics and they follow the song.

![Music page with artwork and a seek bar](screenshots/music.png)

![Music page with lyrics that follow the song](screenshots/lyrics.png)

**Keeps your Mac awake.** Close the lid and your agents keep working. Sleep comes back at the time you choose, or at 20% battery.

![Settings page with the keep awake times](screenshots/settings.png)

**Keeps you focused.** Run a session, take a break, and see how many you finished today.

![Timer page at 25 minutes](screenshots/timer.png)

**Counts your AI tokens.** See today and the last seven days for Claude Code, Codex, Gemini CLI and OpenCode.

![Usage page with a seven-day chart and three tools](screenshots/usage.png)

The screenshots use invented sample data.

## Privacy

Blood Island reads files that are already on your Mac. It does not read login tokens, cookies or the keychain, and it does not store your prompts. Alerts and lyrics are off until you turn them on. Lyrics are the only part that uses the internet: they send the song title, artist and length to [lrclib.net](https://lrclib.net). [Alerts](docs/how-it-works.md#alerts) lists exactly what an alert keeps.

## Docs

| I want to… | Read |
| --- | --- |
| Install it and try it | [Getting started](docs/getting-started.md) |
| Do one task, such as turn on alerts or build it | [Guides](docs/guides.md) |
| Look up a page, flag, file or permission | [Reference](docs/reference.md) |
| Understand how it works | [How it works](docs/how-it-works.md) |

## Contribute

Bug reports and pull requests are welcome. Start with [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE)
