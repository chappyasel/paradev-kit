# paradev-kit

Chappy's Paradev setup, packaged so you can install it with one command.

- **First Light theme**, light and dark. Neutral grays, white or blue controls, and a tighter
  left sidebar:
  - rows about 20% shorter, folder names in bold white;
  - less indent, with folder names lined up under the project name and status icons dimmed;
  - item counts after folder and project names, like "Quick (14)";
  - New and Search moved into the icon rail;
  - even spacing between Sessions and Projects.
- **Right sidebar always open.** Paradev remembers the right sidebar separately for each
  workspace and starts new ones with it closed, so the window jumps as you switch. A small job
  opens it once in every workspace. Hide it in one and it stays hidden there.

## Install

Needs Paradev on macOS. The sidebar changes need Paradev 2.0.11 or later; older versions get the
colors only.

```sh
git clone https://github.com/chappyasel/paradev-kit.git
cd paradev-kit
./install.sh            # follows your Mac's light or dark mode
```

Options: `--dark` or `--light` to pin one look, `--no-sidebar` for the theme only.

The sidebar job uses Paradev's CLI. If the installer says the CLI isn't signed in, run
`~/.paradev/bin/superset auth login` once.

To update, `git pull` and run `./install.sh` again. To remove everything, run `./uninstall.sh`,
which switches Paradev back to its own theme.

## How it works

Paradev themes can carry CSS, so the sidebar changes are CSS rules written against Paradev's
own class names. A Paradev update that renames a class turns its rule off without an error; when
that happens, the fix lands here and `git pull && ./install.sh` picks it up.

The sidebar job is `bin/sidebar-keep-open`, run every two minutes by launchd
(`~/Library/LaunchAgents/com.paradev-kit.sidebar-open.plist`). It keeps the workspaces it has
handled in `~/.local/state/paradev-kit/sidebar-seen` and logs to
`/tmp/com.paradev-kit.sidebar-open.log`.

## Maintainer

The theme is generated in Chappy's `paradev-theme` repo. `scripts/sync-theme` copies the latest
build here.
