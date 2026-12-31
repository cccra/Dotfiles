# A new computer

[← README](../README.md)

1. Install the [packages](#packages).
2. Get this repository and link it. The folders are made first, or Stow links all of `~/.local`
   and programs write their files into the repository.

   ```sh
   git clone https://github.com/cccra/Dotfiles ~/.local/src/dotfiles
   cd ~/.local/src/dotfiles
   mkdir -p ~/.config ~/.local/bin ~/.claude/skills
   stow -t ~ configs scripts
   ~/.local/bin/theme dark
   chsh -s /usr/bin/zsh
   ```

   Stow stops at files that are there already. Move them aside, or run
   `stow --adopt -t ~ configs scripts` to pull them into the repository, and review them with `git diff`.
3. Set up the [keyring](#keyring).
4. If the user is not `gus`, change the paths that `grep -rI /home/gus configs scripts` finds.
5. Log in on tty1, and Hyprland starts.
6. Go through the [one-time settings](#one-time-settings) and the
   [names of the hardware](#names-of-the-hardware).

## One-time settings

These are not in the repository:

- [ ] Hyprland's plugins, for [glass](look.md#glass) and [solid text](look.md#solid-text)
- [ ] `sudo systemctl enable --now power-profiles-daemon`, and the [wait for the network](bar.md#power-mode)
- [ ] [Nextcloud](calendar-and-tasks.md#calendar): the app password, the first sync and the timer
- [ ] Planify and Thunderbird: the Nextcloud account in each
- [ ] Thunderbird: the [add-on](calendar-and-tasks.md#calendar-window) that opens the calendar, and the
      [System theme](look.md#light-and-dark)
- [ ] Zen: Dark Reader's [settings](look.md#light-and-dark), Claude's appearance on System, and
      Lichess's background on Device theme
- [ ] Claude Code: `/theme` → Desktop
- [ ] Spotify: [spicetify](look.md#light-and-dark)
- [ ] Whatsie: its [CSS file](look.md#light-and-dark), and the theme on System
- [ ] Logseq: the [Palette theme](look.md#light-and-dark), for light and dark, and its theme on system
- [ ] LibreOffice: `theme apply` once with it closed
- [ ] The [specification](launcher.md#specification): `gh auth login` and `~/.config/specs/config.toml`
- [ ] Wallpapers in `~/pix/walls`

## Names of the hardware

In `.config/quickshell/services`, for this ThinkPad:

| File               | What                                                        | Find it with                     |
| ------------------ | ----------------------------------------------------------- | -------------------------------- |
| `Network.qml`      | `wlan0` and `enp0s31f6`                                     | `ip link`                        |
| `Battery.qml`      | `BAT1`                                                      | `ls /sys/class/power_supply`     |
| `Brightness.qml`   | `intel_backlight`                                           | `ls /sys/class/backlight`        |
| `SystemStats.qml`  | `coretemp.0` and `thinkpad_hwmon`, for temperature and fan  | `ls /sys/class/hwmon`            |

Monitors are at the top of `.config/hypr/hyprland.lua`, and in the displays panel.

## Packages

The desktop:

```sh
paru -S --needed git stow zsh hyprland hyprlock hypridle hyprsunset hyprpolkitagent \
  hyprshutdown quickshell kitty fuzzel awww adw-gtk-theme qt6ct bibata-cursor-theme ttf-jetbrains-mono-nerd \
  noto-fonts-emoji glib2 libnotify playerctl brightnessctl wireplumber libpulse wiremix iwd impala \
  bluez-utils grim slurp wl-clipboard jq htop fd file xorg-xrdb python-numpy python-pillow
```

Programs that have a key: `zen-browser thunderbird spotify logseq planify claude-desktop`.

Programs that are set up here too: `neovim lf nsxiv mpv zathura libreoffice cava`. The Neovim config
is built on NvChad. It installs its plugins the first time it starts, at the versions in
`lazy-lock.json`.

[Calendar and tasks](calendar-and-tasks.md): `libsecret khal vdirsyncer python-icalendar`

Passwords kept in the [keyring](#keyring): `gnome-keyring`

[Power mode](bar.md#power-mode): `power-profiles-daemon`

[Recording for LibriVox](librivox.md): `ffmpeg glib2 libpulse python-numpy`,
`espeak-ng` to find the exact word for a retake, and `tenacity` to edit by hand

The [pages of a specification](launcher.md#specification) in the launcher: `github-cli poppler zathura
zathura-pdf-poppler`

[Wallpapers](look.md#wallpapers) in JPEG XL or SVG: `libjxl` and `librsvg`

Glass and solid text: `base-devel git cmake meson cpio`, to build [their](look.md#glass)
[plugins](look.md#solid-text)

Leave out other notification daemons, such as `dunst`: D-Bus can start one before Quickshell, which
then receives nothing.

## Keyring

`gnome-keyring` stores the secrets used by `gh`, vdirsyncer, Slack and Chromium.
PAM unlocks it with the login password. The PAM files are in `/etc`, outside
stow, so edit them by hand on each machine.

1. Add the two `pam_gnome_keyring.so` lines to `/etc/pam.d/login`, in this order:

   ```
   auth       requisite    pam_nologin.so
   auth       include      system-local-login
   auth       optional     pam_gnome_keyring.so
   account    include      system-local-login
   session    include      system-local-login
   session    optional     pam_gnome_keyring.so auto_start
   password   include      system-local-login
   ```

2. Add this to the end of `/etc/pam.d/passwd`, so the keyring password follows
   the login password:

   ```
   password   optional     pam_gnome_keyring.so
   ```

3. Reboot and log in. PAM creates a keyring named `login` and unlocks it at each
   login.
4. If a prompt asks for the password of another keyring, such as `Default`, enter
   it and tick "Automatically unlock this keyring whenever I'm logged in". Its
   password is then kept in `login`.

If prompts continue, check that `~/.local/share/keyrings/login.keyring` exists
and run `journalctl -b | grep gkr-pam`.
