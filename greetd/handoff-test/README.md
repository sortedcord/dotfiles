# Native login handoff experiment

This is a separate boot test, not the normal greeter. The test binary adds a freshly allocated, compositor-drawn frame to the active KMS primary plane, with overlays disabled. It closes the framebuffer with `DRM_IOCTL_MODE_CLOSEFB` and skips normal KMS restoration, allowing scanout to continue until the desktop replaces it. Authentication and the desktop compositor are unchanged. It never retains client pixels or requests a modeset.

The test assumes the Motobook's `renderD128`, greeter on VT1, Intel atomic KMS, and systemd-boot with Secure Boot off. Linux can still replace the framebuffer if fbcon takes over or if the desktop needs to modeset. Nested testing cannot establish whether the physical panel flashes.

## Install for one test boot

Build the patched Niri fork with `cargo build --release --locked`. Install its binary as `/usr/local/libexec/niri-handoff-test`. Install `run-greetd` as `/usr/local/libexec/wedgewood-run-greetd` (0755), `greetd.toml` as `/etc/greetd/wedgewood-handoff-test.toml`, `95-wedgewood-handoff.conf` into `/etc/systemd/system/greetd.service.d/`, and `wedgewood-handoff-render-fd.service` into `/etc/systemd/system/` (0644). Reload systemd; do not restart greetd in the active graphical session.

Add a separate systemd-boot entry at `/boot/loader/entries/wedgewood-handoff-test.conf` with `efi /EFI/Linux/arch-linux.efi` and the installed kernel command line plus `wedgewood.handoff=1 fbcon=vc:2-63`. The latter prevents fbcon from taking over the greeter VT but leaves the other VTs available. Select it for one boot with `sudo bootctl set-oneshot wedgewood-handoff-test.conf`; leave the default entry unchanged.

After login, check `journalctl -b -t wedgewood-handoff` for `retained compositor-generated scanout` or `falling back to normal DRM teardown`. If the test does not work, **Ctrl+Alt+F3** should still give you a recovery console. Reboot again to use the normal entry; the test entry does not persist as the default. Cancel a queued test with `sudo bootctl set-oneshot ''`.
