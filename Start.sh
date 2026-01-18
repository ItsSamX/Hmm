#!/bin/bash
set -e

# ------------------------------------------------------------
# General Desktop Config Generator (Pre-GitHub Push)
# ------------------------------------------------------------
# Generates a COMPLETE, neutral desktop config
# inside ./config for bootc-based images.
# ------------------------------------------------------------

echo "🧱 Generating general-purpose desktop configuration..."

BASE_DIR="config"

mkdir -p \
  "$BASE_DIR/hypr" \
  "$BASE_DIR/waybar" \
  "$BASE_DIR/fish" \
  "$BASE_DIR/alacritty"

# ------------------------------------------------------------
# Hyprland (General Desktop)
# ------------------------------------------------------------

cat > "$BASE_DIR/hypr/hyprland.conf" <<'EOF'
# ============================================================
# General-Purpose Hyprland Configuration
# ============================================================

monitor=,preferred,auto,1

# Autostart essentials
exec-once = waybar
exec-once = swww init
exec-once = nm-applet
exec-once = blueman-applet
exec-once = /usr/libexec/polkit-gnome-authentication-agent-1

# Environment
$terminal = alacritty
$menu = rofi -show drun

# Input defaults
input {
  kb_layout = us
  follow_mouse = 1
}

# Layout defaults
general {
  gaps_in = 5
  gaps_out = 10
  border_size = 2
}

master {
  new_is_master = true
}

# Keybindings (Standard Desktop)
bind = SUPER, Return, exec, $terminal
bind = SUPER, R, exec, $menu
bind = SUPER, Q, killactive
bind = SUPER, F, fullscreen
bind = SUPER, M, exit

# Workspace switching
bind = SUPER, 1, workspace, 1
bind = SUPER, 2, workspace, 2
bind = SUPER, 3, workspace, 3
bind = SUPER, 4, workspace, 4
bind = SUPER, 5, workspace, 5

# Move windows
bind = SUPER SHIFT, 1, movetoworkspace, 1
bind = SUPER SHIFT, 2, movetoworkspace, 2
bind = SUPER SHIFT, 3, movetoworkspace, 3
bind = SUPER SHIFT, 4, movetoworkspace, 4
bind = SUPER SHIFT, 5, movetoworkspace, 5
EOF

# ------------------------------------------------------------
# Waybar (Neutral Panel)
# ------------------------------------------------------------

cat > "$BASE_DIR/waybar/config" <<'EOF'
{
  "layer": "top",
  "position": "top",
  "modules-left": ["hyprland/workspaces"],
  "modules-center": ["clock"],
  "modules-right": ["network", "bluetooth", "battery", "tray"],

  "clock": {
    "format": "{:%Y-%m-%d %H:%M}"
  }
}
EOF

cat > "$BASE_DIR/waybar/style.css" <<'EOF'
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
# Fish Shell (Clean Defaults)
# ------------------------------------------------------------

cat > "$BASE_DIR/fish/config.fish" <<'EOF'
# Disable greeting
set -g fish_greeting

# Safe aliases
alias ll="ls -lh"
alias gs="git status"
EOF

# ------------------------------------------------------------
# Alacritty (Neutral Terminal)
# ------------------------------------------------------------

cat > "$BASE_DIR/alacritty/alacritty.toml" <<'EOF'
[window]
padding = { x = 8, y = 8 }
decorations = "none"

[font]
size = 11.0

[font.normal]
family = "monospace"
EOF

# ------------------------------------------------------------
# Done
# ------------------------------------------------------------

echo "✅ General desktop config generated under ./config"
echo "👉 Review → git add config/ → git commit → git push"
