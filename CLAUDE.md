# Dotfiles Repository Guidelines

This file contains important guidelines for managing this dotfiles repository.

## Repository Structure

This repository manages configuration files using symbolic links from the home directory to files in this repository.

It is used on both Arch Linux and macOS. Check the impact on both before changing or removing anything. macOS shell files live in `macos/`, and `setup.zsh` skips Linux-only configs on macOS.

Machine-specific files (`arch/`, `.Brewfile`, `SECURITY.local.md`) are symlinks into the private `dotfiles-private` repository. Commit changes to them there.

## Configuration File Management Rules

### Core Principle
- **All configuration files must be stored in this repository**
- **Use symbolic links to reference them from their expected locations (e.g., ~/.config/)**

### Adding New Configurations

When adding new configuration files:

1. **Place files in the repository structure** that mirrors the home directory
   - Example: `~/.config/hypr/hyprland.conf` → `./config/hypr/hyprland.conf`

2. **Update setup.zsh** to create the appropriate symlinks
   - Use the `create_symlink` function for consistency
   - Add new symlinks in the appropriate section

3. **Do NOT leave configuration files only in ~/.config/** without adding them to this repository

### Existing Configurations

The following configurations are already managed this way:

- `.config/hypr/` - Hyprland window manager configuration
- `.config/sway/` - Sway window manager configuration
- `.config/wezterm/` - WezTerm terminal emulator configuration
- `.config/starship.toml` - Starship prompt configuration
- `.config/chrome-flags.conf` - Chrome/Chromium flags
- `.config/git/` - Git global ignore
- `.config/nvim/` - Neovim (`init.lua`, `lazy-lock.json`, `lua/` linked individually)
- `.config/gh/config.yml`, `.config/herdr/config.toml` - linked as files (their directories hold secrets or runtime state)
- Shell configurations (`.zshrc`, `.zprofile`, `.zshenv`) and `.gitconfig`
- `.config/systemd/user/xdg-desktop-portal-hyprland.service.d/override.conf` - line-buffers the portal log (Linux only)
- `bin/backup-obsidian.sh` - used by the `obsidian-backup` systemd user service
- `bin/pkg-sync.zsh` - Compares installed Arch packages with the lists in `arch/`
- `etc/` - System files for `/etc` (Linux only). Not symlinked: `bin/install-etc.zsh install` copies them as root-owned files (run by the owner, needs sudo)
- Desktop application files in `.local/share/applications/`
- `.githooks/` - Repository git hooks (secret scanning with gitleaks), enabled by `setup.zsh`

### Setup Script

`setup.zsh` is the main setup script that:
- Creates symbolic links from the home directory to this repository
- Backs up existing files before creating symlinks
- Should be run when setting up a new system or after cloning this repository

## When Making Changes

- This repository is public. Keep details that could help an attacker (machine state, exposed services, key types, missing protections) out of tracked files and commit messages, and write them in `SECURITY.local.md`, which links into the private `dotfiles-private` repository
- Always commit configuration file changes to this repository
- Test that symlinks work correctly after modifications
- Keep setup.zsh up to date with any new configuration locations

## Notes

### XWayland HiDPI (Hyprland)

XWayland apps (Steam, an avatar app via Proton) were blurry because Hyprland upscaled them from 1x. Now `xwayland.force_zero_scaling = true` makes them render at native resolution, and each app brings its UI size back:
- Steam and other X11 apps: `Xft.dpi: 144` (1.5x), set by `xrdb` in the Hyprland autostart. `STEAM_FORCE_DESKTOPUI_SCALING` alone had no effect.
- The avatar app: `<UIScaling>150</UIScaling>` in its `editoroption.xml` inside the Proton prefix (not managed here; also settable from the app's settings). The app rewrites this file on exit, so edit it only while the app is closed.
- Side effect: on eDP-1 (scale 1.6) X11 apps are slightly smaller than native Wayland apps, since only one DPI applies.
