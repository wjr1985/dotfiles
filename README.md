# dotfiles
My various dotfiles

## SteamOS

In Desktop Mode, run either script as your normal user (not with `sudo`):

```bash
./setup_steamos_fish.sh
# or
./setup_steamos_zsh.sh
```

These adapt the Arch setups for SteamOS using [Homebrew on Linux](https://docs.brew.sh/Homebrew-on-Linux), with packages in `/home/linuxbrew/.linuxbrew`, fonts in `~/.local/share/fonts`, and shell/tmux configuration in your home directory. Homebrew's initial installation may ask for your sudo password to create its directory under `/home`; set a password with `passwd` first if needed. Downloads require internet access. Packages use precompiled bottles; an unavailable bottle stops setup instead of compiling against SteamOS system headers.

The scripts do not run pacman, disable read-only mode, or change the system login shell. [SteamOS system-image updates can remove packages installed with pacman](https://help.steampowered.com/en/faqs/view/671A-4453-E8D2-323C); keeping these tools under `/home` avoids modifying that image. Update the tools separately with `/home/linuxbrew/.linuxbrew/bin/brew upgrade`.

Set your Konsole profile's Command to `/home/linuxbrew/.linuxbrew/bin/fish` or `/home/linuxbrew/.linuxbrew/bin/zsh`, and choose **MesloLGS Nerd Font** in Appearance. For tmux plugins, press **C-b I** inside tmux after setup.

The fish setup also starts fish automatically for interactive SSH logins with a terminal, using SteamOS's default Bash login shell. It backs up and extends your existing Bash login profile. Remote commands, SCP/SFTP, and local Bash sessions keep their normal behavior; you can still run `bash` inside fish. Rerun `./setup_steamos_fish.sh` to enable this on an existing installation. To disable it, remove the `# Start fish for interactive SSH logins on SteamOS.` comment and the source line immediately below it from your login profile.

Run from any directory. Keep this checkout in place because configs link back to it. Existing configs are backed up with `.bak.<timestamp>.<pid>` names; rerunning reuses clones and matching configs. Both variants use the repo's standard `~/.config` layout and zsh uses `~/.zshrc`; custom `XDG_CONFIG_HOME`/`ZDOTDIR` locations are not supported. The original Arch scripts remain available.

### Mosh on SteamOS

Install Mosh with `/home/linuxbrew/.linuxbrew/bin/brew install mosh`. In Blink's host settings, set **Mosh Parameters → Server** to the absolute path of `steamos/mosh-server` in this checkout (for example, `/home/deck/github/dotfiles/steamos/mosh-server`).

The launcher uses the Homebrew executable and starts it in a systemd user scope. This lets Mosh survive the bootstrap SSH disconnect when SteamOS enables `KillUserProcesses=True`, without changing the system's logout policy. It requires a running systemd user manager, as provided by a normal SteamOS login.
