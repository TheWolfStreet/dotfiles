# Dotfiles

[![NixOS](https://img.shields.io/badge/NixOS-unstable-blue?logo=nixos)](https://nixos.org)
[![Home Manager](https://img.shields.io/badge/Home_Manager-Nix-41439a)](https://github.com/nix-community/home-manager)
[![Hyprland](https://img.shields.io/badge/Hyprland-Wayland-58e1ff?logo=wayland)](https://hyprland.org)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow)](LICENSE)

Multi-host NixOS and Home Manager configuration built around Hyprland and the [ags2-shell](https://github.com/TheWolfStreet/ags2-shell) desktop shell.

![Desktop preview](thumbnail.png)

## Highlights

- **Desktop** - Hyprland, tuigreet, Hyprlock, GTK/Qt theming, and the packaged AGS shell
- **Audio** - PipeWire at 44.1 kHz / 512 samples, writable EasyEffects presets, MIDI hotplug bridge
- **Phone** - KDE Connect remote input and presentation remote via [hyprland-remote-portal](https://github.com/TheWolfStreet/hyprland-remote-portal)
- **Hardware** - AMD, Intel, and NVIDIA modules with native and 32-bit acceleration
- **Apps** - Flatpak with Flathub provisioned declaratively
- **Opt-in** - Gaming, laptop power, containers and VMs, Hermes Agent, security tooling
- **Secure defaults** - Key-only SSH, no root login

---

## Hosts

| Selector | Machine | Notes |
| -------- | ------- | ----- |
| `ironmaiden` | ThinkPad T420, user `ghost` | Legacy Intel VA-API, laptop power, RF/security tooling |
| `nixos` | AMD/NVIDIA desktop, user `tws` | Gaming, virtualization, NVIDIA persistence, Hermes |
| `nixtop` | ASUS TUF Gaming A16, user `tws` | AMD graphics, laptop power, gaming, virtualization, FL Studio |

These carry machine-specific assumptions. Give a new machine its own selector.

---

## Installation

```bash
git clone --recurse-submodules https://github.com/TheWolfStreet/dotfiles.git ~/.dotfiles
```

The path matters: rebuild helpers expect `~/.dotfiles`. For an existing clone, run `git submodule update --init --recursive`.

**1. Identity and hosts** - Edit `flake.nix`:

```nix
defaultUsername = "user";
gitName = "Your Name";
gitEmail = "you@example.com";

hosts = {
  laptop = {};
  desktop = { username = "another-user"; hostname = "workstation"; };
};
```

Each name selects `hosts/<name>.nix`. The username defaults to `defaultUsername`, the hostname to the selector.

**2. Host file** - Create `hosts/<name>.nix`:

```nix
{username, ...}: {
  imports = [./common.nix /etc/nixos/hardware-configuration.nix];

  hardware.amd = { cpu.enable = true; gpu.enable = true; };
  power.enable = true;

  home-manager.users.${username}.wayland.windowManager.hyprland.settings = {
    monitor = [{ output = "eDP-1"; mode = "1920x1080@60"; position = "0x0"; scale = 1; }];
    config.input.kb_layout = "us";
  };
}
```

The hardware configuration stays outside the repository, which is why builds use `--impure`.

**3. Build and boot**

```bash
nixos-rebuild boot --flake ~/.dotfiles#<name> --impure --sudo
sudo reboot
```

On a fresh install, the initial password is the username. Change it with `passwd`.

---

## Host Options

| Option | Enables |
| ------ | ------- |
| `hardware.amd.cpu.enable` | Microcode, `amd_pstate`, Zenpower |
| `hardware.amd.gpu.enable` | AMDGPU and Mesa |
| `hardware.amd.gpu.rocm.enable` | ROCm (default: follows the GPU setting) |
| `hardware.amd.gpu.disablePanelSelfRefresh` | Resume workaround for affected laptop panels |
| `hardware.intel.cpu.enable` | Microcode |
| `hardware.intel.gpu.enable` | Intel graphics and VA-API |
| `hardware.intel.gpu.vaapiDriver` | `modern` (Broadwell and newer) or `legacy` |
| `hardware.nvidia.enable` | Open driver, Wayland, video acceleration |
| `hardware.nvidia.persistence.enable` | Persistence daemon |
| `gaming.enable` | Steam, Gamescope, Gamemode |
| `power.enable` | Laptop power, lid, and suspend policy |
| `virtualisation.enable` | Docker, Podman, libvirt, Distrobox, `nx-vm` |
| `hermes.enable` | Hermes Agent (import `../modules/system/hermes.nix` first) |

Security toolkit, per host:

```nix
home-manager.users.${username}.imports = [../home/pentest.nix];
```

---

## Daily Use

| Command | Action |
| ------- | ------ |
| `nx-switch` | Build and switch |
| `nx-boot` | Build for next boot |
| `nx-test` | Activate without a boot entry |
| `nx-update` | Update inputs and switch |
| `nx-gc` | Collect garbage, keep generations |
| `nx-prune` | Delete old generations and their rollbacks (asks first, `--yes` skips) |
| `nx-vm` | Run the host as a VM (virtualization hosts) |

Shared apps live in `home/packages.nix`; edit, then run `nx-switch`. Don't run `nx-prune` while testing a new generation.

Checks and logs:

```bash
nix fmt -- flake.nix hosts modules home
nix flake check --impure --no-update-lock-file
nix build --impure --no-link .#nixosConfigurations.<name>.config.system.build.toplevel
journalctl --user -u ags.service -b
```

---

## Keybindings

<details>
<summary>Hyprland</summary>

| Binding | Action |
| ------- | ------ |
| `Super + 1..7` | Workspace |
| `Super + Shift + 1..7` | Move window to workspace |
| ``Super + ` `` | Special workspace |
| ``Super + Shift + ` `` | Move window to special workspace |
| `Super + Q` | Close |
| `Super + F` | Fullscreen |
| `Super + Space` | Float |
| `Super + P` | Flip split direction |
| `Super + arrows` | Move window |
| `Super + Shift + arrows` | Resize window |
| `Super + Ctrl + arrows` | Focus direction |
| `Alt + Tab` | Cycle windows |
| `Alt + Shift` | Cycle keyboard layout |
| `Super + R` | Launcher |
| `Super + Tab` | Overview |
| `Super + X` / `B` / `E` | Terminal / browser / files |
| `Super + L` | Lock |
| `Ctrl + Alt + Delete` | Restart AGS shell |
| `Super + mouse` | Move / resize |
| `Print` / `Shift + Print` | Screenshot area / monitor |
| `Super + Print` / `Super + Shift + Print` | Record area / monitor |
| `Shift + XF86AudioMute` | Toggle microphone |
| `Ctrl + F7/F8` | Display brightness |
| `mouse:276` | Push to talk |

</details>

<details>
<summary>tmux (prefix <code>Ctrl+Space</code>)</summary>

| Binding | Action |
| ------- | ------ |
| `c` | New window |
| `"` / `%` | Split |
| `h/j/k/l` | Select pane |
| `d` | Detach |
| `s` / `w` | Choose session / window |
| `v`, then `v`, `y` | Copy mode, select, copy |
| `?` | All bindings |
| `Alt+1..0` (no prefix) | Select window |

Each terminal starts its own session; reattach a detached one with `s` or `tmux attach-session -t <name>`. `Ctrl+h/j/k/l` pass through to the shell and editors.

</details>

<details>
<summary>LF</summary>

| Binding | Action |
| ------- | ------ |
| `V` | Visual select |
| `i` | Page file with bat |
| `x` / `Delete` | Move to trash |

Text selections open together in Neovim; anything else uses the default opener.

</details>

<details>
<summary>Neovim (leader <code>Space</code>)</summary>

LazyVim with Snacks for files, search, and explorer.

| Binding | Action |
| ------- | ------ |
| `<leader>ff` / `fF` | Files: root / cwd |
| `<leader>sg` / `sG` | Grep: root / cwd |
| `<leader>e` / `E` | Explorer: root / cwd |
| `<leader>,` · `H/L` · `<leader>bd` | Pick / prev-next / delete buffer |
| `gd` · `gr` · `K` | Definition, references, docs |
| `<leader>cr` · `<leader>ca` | Rename, code action |
| `<leader>xx` / `xX` | Diagnostics: all / buffer |
| `<leader>cf` | Format |
| `<leader>sk` | Search bindings |
| `Ctrl+x` | Completion (tmux owns `Ctrl+Space`) |

Run `nix develop` before starting Neovim for project toolchains.

</details>

---

## Recovery

- **Boot** - The menu timeout is zero; hold `Space` during startup to pick an older generation.
- **Lock** - From a TTY or SSH, `hyprlock-revive [instance]` relaunches Hyprlock; check the display to confirm.

---

## Notes

- Tracks unstable inputs; `x86_64-linux` only.
- Builds need `--impure`: the hardware configuration and the optional Hermes module are machine-local.
- Closing the lid suspends only on battery with no external display. On AC, docked, or with sleep inhibited from Quick Settings, the panel just turns off.
- EasyEffects autoload presets are named per device; rename them on a new machine.
- EasyEffects, `~/.claude/CLAUDE.md`, and opencode's `AGENTS.md` link to writable files in the checkout. GUI edits change the repository, and rollbacks don't restore them.
- Lazy manages Neovim plugins and its lockfile in the user cache, outside Nix generations.
- Home Manager conflict backups use `.hm-bak`.
- FL Studio setup: [docs/fl-studio-bottles.md](docs/fl-studio-bottles.md) · Shell development: [ags2-shell/README.md](ags2-shell/README.md)

---

## Layout

```text
ags2-shell/               Desktop shell (submodule)
hyprland-remote-portal/   Remote input portal (submodule)
hosts/                    Per-machine settings
modules/                  NixOS: desktop, hardware, system
home/                     Home Manager: desktop, terminal, nvim, dev, scripts
patches/                  Upstream package patches
docs/                     Specialized guides
flake.nix                 Inputs, identities, host registry
```

---

## License

MIT. Provided as-is.
