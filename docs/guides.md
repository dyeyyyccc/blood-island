# Guides

Short steps for one task each.

- [Get alerts from Claude Code and Codex](#get-alerts-from-claude-code-and-codex)
- [Mute or remove alerts](#mute-or-remove-alerts)
- [Let Blood Island control Music](#let-blood-island-control-music)
- [Show lyrics](#show-lyrics)
- [Keep your Mac awake with the lid closed](#keep-your-mac-awake-with-the-lid-closed)
- [Quit the app](#quit-the-app)
- [Build from source](#build-from-source)
- [Make a disk image](#make-a-disk-image)

## Get alerts from Claude Code and Codex

Alerts are off until you turn them on.

1. Hover the pill and open **Settings → Set up…**.
2. Click **Continue**, then click **Enable** beside Claude Code or Codex.
3. For Codex, a panel opens. When Codex is ready, click **Open Hooks** and trust only the Blood Island commands. You can also run `/hooks` in Codex.
4. Restart any Claude Code or Codex session that is already open.

If you built from source, you can use the command line:

```sh
./island --alerts-setup        # shows the change, edits nothing
./island --alerts-setup --yes  # applies it
```

This adds hooks to `~/.claude/settings.json` and `~/.codex/hooks.json`. Your other hooks stay in place. The old files are saved next to them with the ending `.island-backup`.

## Mute or remove alerts

To mute alerts, open **Settings** and choose **Mute alerts**.

To remove the hooks from a source build:

```sh
./island --alerts-remove --yes
```

## Let Blood Island control Music

If you chose **Don't Allow** the first time, open **System Settings → Privacy & Security → Automation** and turn on **Music** under Blood Island. macOS can ask again after an update.

## Show lyrics

1. Play a song in Apple Music.
2. Open the island and choose the **Music** page.
3. Click the speech bubble next to the heart.

Click it again to hide the lyrics. Blood Island remembers your choice. This sends the song title, artist and length to lrclib.net.

If the page says **Could not load lyrics**, check your connection, then turn lyrics off and on.

## Keep your Mac awake with the lid closed

1. Open the island and choose the gear.
2. Choose **1 hour**, **4 hours**, **8 hours** or **No limit**.
3. Type your Mac password when macOS asks.
4. Close the lid when the pill says **Staying awake**.

To end it early, open the gear again and choose **Stop**.

A closed Mac that is working gets warm. Do not put it in a bag while this is on.

## Quit the app

Hover the pill, open **Settings** and choose **Quit**. A right-click on the pill opens the same page. Command-Q does not work, because the island never takes keyboard focus.

From Terminal:

```sh
pkill -x island
```

## Build from source

You need Xcode Command Line Tools (`xcode-select --install`) and [Blood](https://blood-lang.org) 0.0.26.

1. Install Blood:

   ```sh
   curl -fsSL https://blood-lang.org/install.sh -o /tmp/blood-install.sh
   sh /tmp/blood-install.sh --version 0.0.26
   export PATH="$HOME/.blood/bin:$PATH"
   ```

2. Get the code and run it:

   ```sh
   git clone https://github.com/dyeyyyccc/blood-island.git
   cd blood-island
   blood build
   ./island
   ```

If it prints `Island is already running`, quit the installed app first.

To see every page without your own data, add `--demo-sample`. The [reference](reference.md#command-line-flags) lists all flags.

## Make a disk image

You also need Swift 6.2 or later. The first build downloads SwiftTerm.

```sh
macos/package.sh "$PWD/Blood-Island-arm64.dmg"
```

The app is ad-hoc signed. To sign it for distribution, set `SIGNING_IDENTITY` to a Developer ID Application identity. Notarization is a separate step.
