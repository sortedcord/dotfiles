# dotfiles

My personal configs for Arch Linux: niri, kitty, mako, yazi, zellij, Neovim, quickshell, Helide browser flags, `mimeapps.list`, and `user-dirs.dirs`.

## Related projects

- **niri fork:** https://github.com/sortedcord/niri (the niri build this config uses)
- **Helide (Helium fork):** https://github.com/sortedcord/helide
- **wl-kbptr fork:** https://github.com/sortedcord/wl-kbptr (adds a `mouse` mode: pick a spot, then move the pointer with `h`/`j`/`k`/`l` and click with `f`/`d`/`s` until `Escape`). Bound to `Mod+G` in `niri/keybinds/mouse.kdl`. Build and install it with `meson setup build --buildtype=release -Dopencv=enabled && meson compile -C build && sudo meson install -C build`.
- **Neovim config:** https://github.com/sortedcord/nvimconfig (included as the `nvim/` submodule)
- **Quickshell config:** https://github.com/Wedgewood-shell/shell (included as the `quickshell/` submodule)

## Other things I use

- **Howdy (Moto):** https://github.com/sortedcord/howdy-moto
- **Touchpad enhancements:** https://github.com/sortedcord/touchpad-enhancements
- **greetd:** `greetd/` configures [Wedgewood Access](https://github.com/Wedgewood-shell/lockscreen) with a dedicated Niri greeter config for the internal display. Install Wedgewood Access first. Deploy `config.toml` and `niri.kdl` to `/etc/greetd/` (mode `0644`), and `run-wedgewood-greeter` alongside them (mode `0755`). Install `pam-greeter.conf` as `/etc/pam.d/greetd-greeter` so the unprivileged greeter starts with the stock PAM stack. For this machine, `pam.conf` is the optional `/etc/pam.d/greetd` replacement with last-user tracking and Howdy/keyring hooks; it requires the installed Howdy module and updated Howdy Moto keyring helper. Install `wedgewood-keyring-unlock.service` into `/etc/systemd/system/` and reload systemd; PAM queues the unit after sign-in rather than waiting for it. Do not let greetd fall back to the modified human login stack for the greeter account. Back up the current config and PAM stack. Install root-owned copies, not symlinks. `install.sh` does not deploy them.
- **Boot lock:** both greetd configs (`config.toml` and `handoff-test/greetd.toml`) auto-log in `sortedcord` *already locked* on the first start after boot, so the Wedgewood lock screen is the login screen and Crystallize keeps animating through sign-in. greetd runs that session through `/etc/pam.d/greetd` without authenticating, so `pam.conf` has no auth jumps, and its keyring hook (`wedgewood-keyring-after-login`, installed to `/usr/local/libexec/`, mode `0755`) only starts the unlock for logins authenticated by the greeter. The lock screen unlocks the keyring after its own authentication through `50-wedgewood-keyring.rules` (install to `/etc/polkit-1/rules.d/`). That rule lets any `sortedcord` process in the active local session start the unlock unit; it cannot check that the lock screen authenticated. `pam-lock.conf` is the lock screen's `/etc/pam.d/wedgewood-access` (face first, then password). `niri/config.kdl` starts the wallpaper (`niri/scripts/start-wallpaper`) and `wedgewood-lock --startup`, keeps the wallpaper under the lock screen, and sets the lock screen's environment. Session apps should not start beneath the boot lock (a keyring request then prompts invisibly and lingers after you sign in), so `wedgewood-wait-unlock.service` (install to `/etc/systemd/user/`) waits for the boot lock to be released, and `50-wedgewood-wait-unlock.conf` (install to `/etc/systemd/user/app-.service.d/`) orders every `app-*.service`, including XDG autostart, after it. The lock screen releases the boot lock only after the keyring unlock finishes. To turn the boot lock off, remove the `[initial_session]` blocks from the installed greetd configs; greetd then shows the greeter at boot.
- **Shutdown:** `shutdown/wedgewood-black-shutdown.service` clears and blanks the local VT just before final power-off or reboot, without disabling the watchdog. Install `wedgewood-blank-console` into `/usr/local/libexec/` (mode `0755`) and the unit into `/etc/systemd/system/` (mode `0644`), then enable the unit without starting it. Install `greetd/90-wedgewood-cursor.conf` in `/etc/systemd/system/greetd.service.d/` and reload systemd to hide the text cursor on greetd's VT1 before the compositor takes over and before greetd stops. This leaves recovery TTYs alone. Disable the unit and remove the drop-in to restore the usual console transition. The desktop Power Menu separately fades the screens before requesting shutdown.
- **keyd:** key remapping config in `keyd/`. The installer links `default.conf`, `rkn80.conf`, and `toadone.conf` into `/etc/keyd/` (uses `sudo`). Reload with `sudo keyd reload`.

- **Power tuning:** files in `power/` are linked into the system config directories by `install.sh` (uses `sudo`): `99-battery.conf` to `/etc/sysctl.d/`, `snd-hda-intel-power.conf` to `/etc/modprobe.d/`, and `90-pci-runtime-pm.rules` to `/etc/udev/rules.d/`. They take effect on reboot, or immediately with `sudo sysctl --system && sudo udevadm control --reload && sudo udevadm trigger --subsystem-match=pci --action=add`.

## Clone

Clone with submodules so `nvim/` and `quickshell/` are populated:

```sh
git clone --recurse-submodules git@github.com:sortedcord/dotfiles.git ~/Projects/dotfiles
```

If you already cloned without submodules, fetch them with:

```sh
cd ~/Projects/dotfiles
git submodule update --init --recursive
```

## Install

```sh
cd ~/Projects/dotfiles
./install.sh
```

The script symlinks each item into `~/.config`:

- `kitty`, `mako`, `niri`, `yazi`, `zellij`, `nvim`, `quickshell`
- `helide-browser-flags.conf`, `mimeapps.list`, `user-dirs.dirs`

It also installs the Wedgewood GTK theme in `gtk-theme-wedgewood/` (linked to `~/.local/share/themes/Wedgewood`) and the Wedgewood qBittorrent theme in `qbittorrent-theme-wedgewood/`. Your previous GTK settings and CSS are backed up to `~/.config/gtk-theme-backup-<timestamp>`. Re-running the script skips these steps if the themes are already active. They are skipped entirely when `TARGET` is set.

If a path already exists in `~/.config`, it is renamed to `<name>.old` before the symlink is created. If `<name>.old` is already taken, the script uses `<name>.old.<timestamp>` instead. Re-running the script is safe: items that are already linked are skipped.

To undo, remove the symlink and rename the `.old` back, for example:

```sh
rm ~/.config/kitty && mv ~/.config/kitty.old ~/.config/kitty
```

To test without touching your real config, point the script at another directory:

```sh
TARGET=/tmp/dotfiles-test ./install.sh
```

## Updating

```sh
cd ~/Projects/dotfiles
git pull --recurse-submodules
git submodule update --init --recursive --remote --merge
```

`nvim/` tracks `master` and `quickshell/` tracks `main` (set in `.gitmodules`), so `--remote` moves each one to its branch tip instead of the commit recorded earlier. Changes to those submodules are committed and pushed in their own repos first. Then commit the updated submodule pointer here so it records the new commit.

## Credits

- **Flag emojis for Windows:** https://github.com/Chasmical/flag-emojis-for-windows
