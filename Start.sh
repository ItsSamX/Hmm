#!/bin/bash
set -e

# ------------------------------------------------------------
# Universal bootc Hyprland OS Bootstrapper
# ------------------------------------------------------------
# Generates a complete bootc repo with configs, Containerfile,
# and GitHub Actions workflow in a single shot.
# ------------------------------------------------------------

PROJECT="universal-bootc-hypr"
echo "🚀 Creating Universal bootc Hyprland OS: $PROJECT"

# Create project structure
mkdir -p "$PROJECT"/{.github/workflows,config/{hypr,waybar,fish,alacritty}}
cd "$PROJECT"

# ------------------------------------------------------------
# Containerfile
# ------------------------------------------------------------
cat > Containerfile <<'EOF'
FROM quay.io/fedora/fedora-bootc:41

LABEL ostree.bootable="true" \
      bootc.version="1" \
      org.opencontainers.image.title="Universal Hyprland bootc" \
      org.opencontainers.image.description="General-purpose immutable Fedora Hyprland desktop"

ENV LANG=en_US.UTF-8
ENV LC_ALL=en_US.UTF-8

# 1. Firmware & hardware support
RUN dnf install -y \
    linux-firmware \
    pciutils \
    usbutils \
    && dnf clean all

# 2. Core system services
RUN dnf install -y \
    NetworkManager \
    bluez \
    tlp \
    seatd \
    polkit \
    polkit-gnome \
    xorg-x11-server-Xwayland \
    xdg-user-dirs \
    flatpak \
    xdg-desktop-portal \
    blueman \
    && dnf clean all

# Enable services
RUN systemctl enable \
    NetworkManager \
    bluetooth \
    tlp \
    seatd

# 3. GUI Layer (Hyprland)
RUN dnf install -y \
    hyprland \
    xdg-desktop-portal-hyprland \
    waybar \
    rofi-wayland \
    dunst \
    swww \
    alacritty \
    sddm \
    && dnf clean all

# Enable SDDM and set default graphical target
RUN systemctl enable sddm \
    && systemctl set-default graphical.target

# Wayland session entry
RUN mkdir -p /usr/share/wayland-sessions && \
    echo -e "[Desktop Entry]\nName=Hyprland\nExec=Hyprland\nType=Application" \
    > /usr/share/wayland-sessions/hyprland.desktop

# 4. Host tools
RUN dnf install -y \
    podman \
    distrobox \
    git \
    just \
    fish \
    neovim \
    && dnf clean all

# 5. User defaults
COPY config/ /etc/skel/.config/
RUN chmod -R 755 /etc/skel/.config
RUN echo '%wheel ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/wheel
EOF

# ------------------------------------------------------------
# Hyprland config
# ------------------------------------------------------------
cat > config/hypr/hyprland.conf <<'EOF'
monitor=,preferred,auto,1

# Autostart essential apps
exec-once = waybar
exec-once = swww init
exec-once = blueman-applet

# Environment
$terminal = alacritty
$menu = rofi -show drun

# Keybindings
bind = SUPER, Return, exec, $terminal
bind = SUPER, R, exec, $menu
bind = SUPER, Q, killactive
bind = SUPER, M, exit

# Workspace switching
bind = SUPER, 1, workspace, 1
bind = SUPER, 2, workspace, 2
bind = SUPER, 3, workspace, 3
bind = SUPER, 4, workspace, 4
bind = SUPER, 5, workspace, 5

# Window movement
bind = SUPER SHIFT, 1, movetoworkspace, 1
bind = SUPER SHIFT, 2, movetoworkspace, 2
bind = SUPER SHIFT, 3, movetoworkspace, 3
bind = SUPER SHIFT, 4, movetoworkspace, 4
bind = SUPER SHIFT, 5, movetoworkspace, 5

# Layout defaults
general { gaps_in = 5 gaps_out = 10 border_size = 2 }
master { new_is_master = true }
EOF

# ------------------------------------------------------------
# Waybar config
# ------------------------------------------------------------
cat > config/waybar/config <<'EOF'
{
  "layer": "top",
  "modules-left": ["hyprland/workspaces"],
  "modules-center": ["clock"],
  "modules-right": ["network", "bluetooth", "battery", "tray"],
  "clock": { "format": "{:%Y-%m-%d %H:%M}" }
}
EOF

cat > config/waybar/style.css <<'EOF'
* {
  font-family: Sans;
  font-size: 12px;
}

window#waybar {
  background: #1e1e2e;
  color: #cdd6f4;
}

#workspaces button.active {
  background: #89b4fa;
  color: #1e1e2e;
}
EOF

# ------------------------------------------------------------
# Fish shell config
# ------------------------------------------------------------
cat > config/fish/config.fish <<'EOF'
# Disable greeting
set -g fish_greeting

# Safe aliases
alias ll="ls -lh"
alias gs="git status"
EOF

# ------------------------------------------------------------
# Alacritty config
# ------------------------------------------------------------
cat > config/alacritty/alacritty.toml <<'EOF'
[window]
padding = { x = 8, y = 8 }
decorations = "none"

[font]
size = 11.0

[font.normal]
family = "monospace"
EOF

# ------------------------------------------------------------
# GitHub Actions workflow
# ------------------------------------------------------------
cat > .github/workflows/build.yml <<'EOF'
name: Build Universal bootc Image

on:
  push:
    branches: [ main ]
  schedule:
    - cron: '0 0 * * 1'

env:
  IMAGE_NAME: universal-hypr-os
  REGISTRY: ghcr.io/${{ github.repository_owner }}

jobs:
  build:
    runs-on: ubuntu-latest
    permissions:
      contents: read
      packages: write

    steps:
      - uses: actions/checkout@v4

      - name: Login to GHCR
        uses: redhat-actions/podman-login@v1
        with:
          registry: ghcr.io
          username: ${{ github.actor }}
          password: ${{ secrets.GITHUB_TOKEN }}

      - name: Build image
        uses: redhat-actions/buildah-build@v2
        with:
          image: ${{ env.IMAGE_NAME }}
          tags: latest
          containerfiles: |
            ./Containerfile

      - name: Push image
        uses: redhat-actions/push-to-registry@v2
        with:
          image: ${{ env.IMAGE_NAME }}
          tags: latest
          registry: ${{ env.REGISTRY }}
EOF

# ------------------------------------------------------------
# Git init
# ------------------------------------------------------------
git init
git branch -M main
git add .
git commit -m "Initial universal bootc Hyprland OS"

echo "✅ Universal bootc Hyprland OS repo created!"
echo "👉 cd $PROJECT → Review files → git push"
