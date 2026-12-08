#!/usr/bin/env zsh

# Dotfiles setup script
# This script creates symbolic links from the home directory to the dotfiles repository

set -e

# Color output
autoload -U colors && colors

DOTFILES_DIR="${HOME}/ghq/github.com/yuyagishita/dotfiles"
PRIVATE_DIR="${HOME}/ghq/github.com/yuyagishita/dotfiles-private"

echo "${fg[cyan]}Starting dotfiles setup...${reset_color}\n"

# Check if dotfiles directory exists
if [[ ! -d "$DOTFILES_DIR" ]]; then
    echo "${fg[red]}Error: Dotfiles directory not found at $DOTFILES_DIR${reset_color}"
    exit 1
fi

# Function to create symbolic link with backup
create_symlink() {
    local source="$1"
    local target="$2"

    if [[ -e "$target" && ! -L "$target" ]]; then
        echo "${fg[yellow]}Backing up existing file: $target -> ${target}.backup${reset_color}"
        mv "$target" "${target}.backup"
    elif [[ -L "$target" ]]; then
        echo "${fg[blue]}Removing existing symlink: $target${reset_color}"
        rm "$target"
    fi

    ln -sf "$source" "$target"
    echo "${fg[green]}✓${reset_color} Created symlink: $target -> $source"
}

echo "${fg[cyan]}Setting up shell configuration...${reset_color}"
if [[ "$(uname -s)" == "Darwin" ]]; then
    create_symlink "$DOTFILES_DIR/macos/.zprofile" "$HOME/.zprofile"
    create_symlink "$DOTFILES_DIR/macos/.zshrc" "$HOME/.zshrc"
else
    create_symlink "$DOTFILES_DIR/.zprofile" "$HOME/.zprofile"
    create_symlink "$DOTFILES_DIR/.zshenv" "$HOME/.zshenv"
    create_symlink "$DOTFILES_DIR/.zshrc" "$HOME/.zshrc"
fi
create_symlink "$DOTFILES_DIR/.gitconfig" "$HOME/.gitconfig"

echo "\n${fg[cyan]}Setting up .config directory...${reset_color}"
mkdir -p "$HOME/.config"

if [[ "$(uname -s)" != "Darwin" ]]; then
    create_symlink "$DOTFILES_DIR/.config/hypr" "$HOME/.config/hypr"
    create_symlink "$DOTFILES_DIR/.config/sway" "$HOME/.config/sway"
    create_symlink "$DOTFILES_DIR/.config/waybar" "$HOME/.config/waybar"
    create_symlink "$DOTFILES_DIR/.config/hyprpanel" "$HOME/.config/hyprpanel"
    create_symlink "$DOTFILES_DIR/.config/fuzzel" "$HOME/.config/fuzzel"
    create_symlink "$DOTFILES_DIR/.config/chrome-flags.conf" "$HOME/.config/chrome-flags.conf"
fi
create_symlink "$DOTFILES_DIR/.config/wezterm" "$HOME/.config/wezterm"
create_symlink "$DOTFILES_DIR/.config/starship.toml" "$HOME/.config/starship.toml"
create_symlink "$DOTFILES_DIR/.config/git" "$HOME/.config/git"

# Link individual files where the directory also holds secrets or runtime state
mkdir -p "$HOME/.config/nvim" "$HOME/.config/gh" "$HOME/.config/herdr"
create_symlink "$DOTFILES_DIR/.config/nvim/init.lua" "$HOME/.config/nvim/init.lua"
create_symlink "$DOTFILES_DIR/.config/nvim/lazy-lock.json" "$HOME/.config/nvim/lazy-lock.json"
create_symlink "$DOTFILES_DIR/.config/nvim/lua" "$HOME/.config/nvim/lua"
create_symlink "$DOTFILES_DIR/.config/gh/config.yml" "$HOME/.config/gh/config.yml"
create_symlink "$DOTFILES_DIR/.config/herdr/config.toml" "$HOME/.config/herdr/config.toml"

if [[ "$(uname -s)" != "Darwin" ]]; then
    echo "\n${fg[cyan]}Setting up scripts...${reset_color}"
    mkdir -p "$HOME/bin"
    create_symlink "$DOTFILES_DIR/bin/backup-obsidian.sh" "$HOME/bin/backup-obsidian.sh"

    echo "\n${fg[cyan]}Setting up systemd user units...${reset_color}"
    mkdir -p "$HOME/.config/systemd/user/xdg-desktop-portal-hyprland.service.d"
    create_symlink "$DOTFILES_DIR/.config/systemd/user/xdg-desktop-portal-hyprland.service.d/override.conf" "$HOME/.config/systemd/user/xdg-desktop-portal-hyprland.service.d/override.conf"

    echo "\n${fg[cyan]}Setting up desktop applications...${reset_color}"
    mkdir -p "$HOME/.local/share/applications"

    create_symlink "$DOTFILES_DIR/.local/share/applications/code.desktop" "$HOME/.local/share/applications/code.desktop"
    create_symlink "$DOTFILES_DIR/.local/share/applications/discord.desktop" "$HOME/.local/share/applications/discord.desktop"
    create_symlink "$DOTFILES_DIR/.local/share/applications/obsidian.desktop" "$HOME/.local/share/applications/obsidian.desktop"
fi

echo "\n${fg[cyan]}Applying security settings...${reset_color}"
git -C "$DOTFILES_DIR" config core.hooksPath .githooks
[[ -f "$HOME/.zshrc_private" ]] && chmod 600 "$HOME/.zshrc_private"

if [[ -d "$PRIVATE_DIR" ]]; then
    echo "\n${fg[cyan]}Linking private files...${reset_color}"
    git -C "$PRIVATE_DIR" config core.hooksPath "$DOTFILES_DIR/.githooks"
    if [[ "$(uname -s)" == "Darwin" ]]; then
        create_symlink "$PRIVATE_DIR/macos/Brewfile" "$DOTFILES_DIR/.Brewfile"
        create_symlink "$PRIVATE_DIR/SECURITY.mac.md" "$DOTFILES_DIR/SECURITY.local.md"
    else
        create_symlink "$PRIVATE_DIR/arch" "$DOTFILES_DIR/arch"
        create_symlink "$PRIVATE_DIR/SECURITY.arch.md" "$DOTFILES_DIR/SECURITY.local.md"
    fi
fi

echo "\n${fg[green]}✓ Dotfiles setup completed successfully!${reset_color}"
echo "${fg[cyan]}Please restart your shell or run 'source ~/.zshrc' to apply changes.${reset_color}"
