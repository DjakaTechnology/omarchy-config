# Agent instructions

This repo holds one user's Omarchy customizations. You apply them to the machine
you run on, or capture changes from that machine back into the repo. There is no
install script: you decide what fits this machine's hardware and verify it.

If an `omarchy` skill is available, read it first. Never edit `/usr/share/omarchy/`.

## Layout

Each folder mirrors the filesystem: `home/` maps to `~`, `etc/` maps to `/etc`.

| Folder | Apply when |
|---|---|
| `shared/` | Always. |
| `laptop/` | The machine has a lid (`/proc/acpi/button/lid/*` exists, or `hostnamectl chassis` says `laptop`). |
| `hosts/<hostname>/` | The hostname matches (`cat /etc/hostname`) **and** the hardware still matches the notes below. These are fixes for one machine's hardware; never copy them to another machine. |

A file in a more specific folder replaces the same path from a less specific one
(`hosts/` over `laptop/` over `shared/`).

## Apply (repo to machine)

1. Work out which folders apply. Tell the user which ones and why.
2. For each file, compare it with the machine's copy (`diff -u`). Skip identical files.
   A machine file that has content the repo doesn't is a local change. Ask before
   overwriting it, or capture it first.
3. Before overwriting a file, back it up next to itself as `<file>.bak.<unix-time>`.
   Plugin and theme folders: copy the folder, don't delete files the repo lacks.
4. `/etc` files: install as root with mode 644 (`sudo install -D -m 644 -o root -g root`).
   Use `sudo` in a visible terminal, otherwise `pkexec` with a reason (see the omarchy skill).
5. Apply and verify by what changed:

| Changed | Apply | Verify |
|---|---|---|
| `~/.config/hypr/*.lua` | `hyprctl reload` | `hyprctl configerrors` is empty; `hyprctl getoption` for options you touched |
| `~/.config/omarchy/plugins/*` | `omarchy plugin validate <folder>`, then `omarchy restart shell` (plugin edits load only on restart) | `omarchy plugin list` shows it; `journalctl --user -t omarchy-shell --since -1min` has no errors for it |
| `~/.config/omarchy/shell.json` | hot-reloads | the bar shows the widgets in `bar.layout` |
| `~/.config/omarchy/shell.toml` | `omarchy restart shell` | |
| `~/.config/omarchy/themes/*` | nothing; it becomes selectable | `omarchy theme set <slug>` only if the user asks |
| `~/.config/uwsm/*` | takes effect at next login | tell the user |
| `~/.config/systemd/user/*.service` | `systemctl --user daemon-reload`, `enable --now` | `systemctl --user is-active <unit>` |
| `/etc/systemd/logind.conf.d/*` | `sudo systemctl reload systemd-logind` | `busctl get-property org.freedesktop.login1 /org/freedesktop/login1 org.freedesktop.login1.Manager <Property>` |
| `/etc/sysctl.d/*` | `sudo sysctl --system` | `sysctl <key>` |
| `/etc/udev/rules.d/*` | `sudo udevadm control --reload` | |
| `/etc/limine-entry-tool.d/*` | `sudo limine-update` | after reboot, `/proc/cmdline` has the parameter |
| `/etc/modprobe.d/*` | takes effect at reboot | tell the user |

Never reboot or log the user out yourself; say what needs it.

## Capture (machine to repo)

1. For every file the repo tracks in a folder that applies to this machine, copy
   the machine's version back if it differs. Include new files inside tracked
   plugin and theme folders.
2. Put new customizations in the narrowest folder that fits. Something that
   depends on this machine's GPU, panel, sound card or firmware goes in
   `hosts/<hostname>/`, and gets a line in the notes below saying what it fixes.
3. Before adding something, check it isn't already an Omarchy default
   (`/usr/share/omarchy/config/`, `/usr/share/omarchy/default/`) or written by
   Omarchy's installer or migrations (`grep -r` in `/usr/share/omarchy/install`
   and `/usr/share/omarchy/migrations`). Those are reinstalled by Omarchy and don't belong here.
4. Never commit secrets, tokens, machine UUIDs, or files with `.bak` in the name.
5. Update the notes below, commit, and push.

## What's here

### `shared/`

- `hypr/bindings.lua`: screenshot on Super+Shift+S, screen recording on
  Super+Shift+R, Nautilus as the file manager (install `nautilus` if missing).
- `hypr/input.lua`: touchpad natural scrolling.
- `omarchy/shell.json`: bar layout (glassy, top, world clocks including Tokyo,
  Tailscale widget, RAM widget, `dtechnology.power` in place of `omarchy.power`,
  `dtechnology.menu` in place of `omarchy.menu`), dock hidden, idle times. The
  clones must be installed before this file, or the bar shows nothing in their
  place. The Tailscale widget needs Tailscale: `omarchy install service tailscale`
  if `command -v tailscale` finds nothing.
- `omarchy/shell.toml`: base font size 14.
- `omarchy/plugins/dtechnology.memory`: RAM usage bar widget; click opens btop.
- `omarchy/plugins/dtechnology.power`: clone of the stock `omarchy.power` popup
  with a *Dedicated GPU* section that runs `omarchy-device-gpu-hybrid`
  (supergfxd). The section shows only when the machine has an NVIDIA GPU *and*
  another display GPU, so a desktop with only an NVIDIA card never offers to
  turn it off. It is a clone: when Omarchy updates `omarchy.power`
  (`/usr/share/omarchy/shell/plugins/panels/power`), port the upstream changes
  into it, keeping the GPU section.
- `omarchy/plugins/dtechnology.menu`: clone of the stock `omarchy.menu`
  (Super+Space launcher). Its search line is a normal text box
  (`SearchField.qml`): visible caret, Left/Right/Home/End, Shift and mouse
  selection, Ctrl+A/C/X/V/Z. Stock Omarchy makes it append-only. Right still
  opens the selected row and Delete still uninstalls the selected app, but only
  when the caret is at the end with nothing selected; Ctrl+U clears. All edits
  are in `SearchField.qml` and the `keyCatcher` key handler and `filterInput`
  in `Menu.qml`. When Omarchy updates `omarchy.menu`
  (`/usr/share/omarchy/shell/plugins/menu`), re-clone it
  (`omarchy plugin clone omarchy.menu`) and re-apply those edits, or port the
  upstream diff into the clone.
- `omarchy/themes/slate`, `omarchy/themes/winter-dawn`: custom themes. The
  laptop uses Winter Dawn.
- `uwsm/env.d/figma`: the Figma AppImage runs on native Wayland.
- `/etc/sysctl.d/99-sysctl.conf`: `net.ipv4.tcp_mtu_probing=1`.

### `laptop/`

- `/etc/systemd/logind.conf.d/40-lid-suspend-on-power.conf`: suspend when the
  lid closes on the charger too. Omarchy's `30-lid-external-power.conf` sets it
  to `ignore`, so a laptop closed on the charger and then unplugged stayed awake
  in a bag and got hot. Docked (external monitor) still ignores the lid. Verify
  `HandleLidSwitchExternalPower` reads `suspend`.

### `hosts/dtech-arch/`

ASUS laptop, AMD Radeon 890M (Strix) iGPU + NVIDIA RTX 4060 Max-Q, built-in
2560x1600 panel `eDP-2`. Check `lspci` still shows that hardware before applying.

- `hypr/looknfeel.lua`: `cursor.no_hardware_cursors = true`. The 890M's
  hardware cursor blinks and vanishes over Chromium and Zen when idle.
- `hypr/monitors.lua`: scale 1.6 for the panel.
- `uwsm/env-hyprland`: `AQ_NO_MODIFIERS=1`, `AQ_NO_ATOMIC=1`. Aquamarine's DCC
  modifiers and atomic KMS fail on this panel. Must be set before Hyprland
  starts, so it can't live in the Lua config.
- `wireplumber/wireplumber.conf.d/alsa-soft-mixer.conf` +
  `systemd/user/speaker-master-level.service`: PipeWire uses software volume,
  so nothing manages the codec's ALSA `Master` any more. It was stuck at 64%
  (−23 dB) under every volume level, which made the speakers useless below
  40–50%. The service sets `Master` to 100% (0 dB) at login. Verify:
  `amixer -c Generic_1 get Master` shows `[0.00dB]`, and
  `pactl get-sink-volume easyeffects_sink` is 100% (EasyEffects' input sink
  must stay at unity; the speaker sink is the volume control).
- `systemd/user/fix-internal-mic.service`: unmutes and boosts the internal mic
  (ALSA card 2, source `alsa_input.pci-0000_65_00.6.analog-stereo`).
- `/etc/limine-entry-tool.d/amd-gpu-memory.conf`: `ttm.pages_limit`, the RAM the
  iGPU may use, sized for this machine's RAM.
- `/etc/limine-entry-tool.d/rtc-alarm.conf`: `rtc_cmos.use_acpi_alarm=1`.
- `/etc/modprobe.d/disable-usb-autosuspend.conf`: USB autosuspend off.

### `hosts/dtech-pc/`

Desktop (no lid), AMD Radeon RX 9070 (Navi 48), Ryzen onboard audio. Check
`lspci` still shows that GPU before applying. Uses the Sumi theme: don't apply
the `shared/` themes here.

- `hypr/hyprland.lua`: idle inhibit while Minecraft Dungeons, Palworld and
  Minecraft Bedrock (GDK) are focused, so the screensaver doesn't start mid-game.
- `hypr/monitors.lua`: scale 1.6 for every monitor.
- `omarchy/shell.json`: this PC's own bar: opaque background, weather before
  the world clocks, stock `omarchy.power`, and pinned dock apps. Replaces the
  shared file entirely, so port shared bar changes here by hand.
- `omarchy/shell.toml`: base font size 12.
- `foot/foot.ini`: `workers=0` (foot renders on its main thread).
- `xdg-desktop-portal/hyprland-portals.conf`: GTK file chooser (Nautilus's)
  instead of Folio's. Takes effect after `systemctl --user restart xdg-desktop-portal`.
- `/etc/modprobe.d/disable-usb-autosuspend.conf` exists on this PC too, but
  Omarchy's own `omarchy-usb-autosuspend.conf` sets the same option, so it isn't kept.

## Not here, on purpose

- Omarchy's own audio popup and volume keys are used as-is. They already set
  the speakers' volume rather than EasyEffects' virtual sink.
- `/etc/modprobe.d/hid_apple.conf`, `nvidia.conf`, the Shure MV7+ udev rule, the
  `owe` theme hook: Omarchy's installer and migrations write these.
- `/etc/supergfxd.conf`: GPU mode is machine state; set it from the power popup.
- Hibernation (`resume.conf`): holds this disk's UUID; set up with Omarchy's own tool.
