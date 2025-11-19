#!/bin/bash

# Final clean MangoWC + DMS setup script
# Optimized for silkaka54 split keyboard + English environment
# Only DMS bar & menus – no rofi, waybar, swaync, wlsunset, fcitx5, etc.

if [ "$EUID" -eq 0 ]; then
  echo "Error: Do not run this script as root or with sudo. Run it as your regular user."
  exit 1
fi

set -e

echo "Updating system..."
sudo pacman -Syu --noconfirm

echo "Installing base tools..."
sudo pacman -S --noconfirm git base-devel go

echo "Installing yay if missing..."
if ! command -v yay &> /dev/null; then
    git clone https://aur.archlinux.org/yay.git
    cd yay
    makepkg -si --noconfirm
    cd ..
    rm -rf yay
fi

echo "Installing MangoWC and core dependencies..."
sudo pacman -S --noconfirm wayland wayland-protocols libinput libdrm libxkbcommon pixman meson ninja libdisplay-info libliftoff hwdata seatd pcre2 xorg-xwayland pipewire pipewire-pulse xdg-desktop-portal-wlr xdg-desktop-portal xdg-desktop-portal-gtk gnome-keyring accountsservice
yay -S --noconfirm mangowc-git scenefx-git

echo "Enabling seatd..."
sudo systemctl enable --now seatd

echo "Installing Ghostty terminal..."
sudo pacman -S --noconfirm ghostty

echo "Installing Google Chrome..."
yay -S --noconfirm google-chrome

echo "Setting Chrome as default browser..."
unset BROWSER
xdg-settings set default-web-browser google-chrome.desktop
xdg-mime default google-chrome.desktop x-scheme-handler/http
xdg-mime default google-chrome.desktop x-scheme-handler/https
xdg-mime default google-chrome.desktop text/html

echo "Installing Dank Material Shell (DMS)..."
yay -S --noconfirm dms-shell-git quickshell-git

echo "Installing remaining useful tools (no bars, menus, notifications or input methods)..."
yay -S --noconfirm wl-clipboard cliphist grim slurp satty-git yazi brightnessctl pamixer swaylock bibata-cursor-theme-bin qt5ct

echo "Creating clean MangoWC config..."
mkdir -p ~/.config/mango/scripts ~/.config/mango/wallpaper

# Minimal autostart – only essentials + DMS
cat << 'EOF' > ~/.config/mango/autostart.sh
#!/bin/bash
set +e

# Environment
dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP=wlroots

# Clipboard persistence & history
wl-clip-persist --clipboard regular &
wl-paste --type text --watch cliphist store &

# Polkit
/usr/lib/xfce-polkit/xfce-polkit &

# DMS (this starts the bar, launcher, notifications, everything)
dms run
EOF
chmod +x ~/.config/mango/autostart.sh

# bind.conf – Super-centric, ergonomic for silkaka54 split keyboard
cat << 'EOF' > ~/.config/mango/bind.conf
# Reload & quit
bind=SUPER,r,reload_config
bind=SUPER,m,quit

# Terminal & browser
bind=SUPER,Return,spawn,ghostty
bind=SUPER,b,spawn,google-chrome

# Kill
bind=SUPER,q,killclient

# Focus
bind=SUPER,h,focusdir,left
bind=SUPER,j,focusdir,down
bind=SUPER,k,focusdir,up
bind=SUPER,l,focusdir,right
bind=SUPER,Tab,focusstack,next

# Move window
bind=SUPER+SHIFT,h,movedir,left
bind=SUPER+SHIFT,j,movedir,down
bind=SUPER+SHIFT,k,movedir,up
bind=SUPER+SHIFT,l,movedir,right

# Tags (Super + number)
bind=SUPER,1,view,1,0
bind=SUPER,2,view,2,0
bind=SUPER,3,view,3,0
bind=SUPER,4,view,4,0
bind=SUPER,5,view,5,0
bind=SUPER,6,view,6,0
bind=SUPER,7,view,7,0
bind=SUPER,8,view,8,0
bind=SUPER,9,view,9,0

bind=SUPER+SHIFT,1,tag,1,0
bind=SUPER+SHIFT,2,tag,2,0
bind=SUPER+SHIFT,3,tag,3,0
bind=SUPER+SHIFT,4,tag,4,0
bind=SUPER+SHIFT,5,tag,5,0
bind=SUPER+SHIFT,6,tag,6,0
bind=SUPER+SHIFT,7,tag,7,0
bind=SUPER+SHIFT,8,tag,8,0
bind=SUPER+SHIFT,9,tag,9,0

# Layouts & states
bind=SUPER,f,togglefullscreen
bind=SUPER+t,togglefloating
bind=SUPER+space,toggleoverview
bind=SUPER+n,switch_layout

# Screenshot
bind=SUPER+s,spawn_shell,grim -g "$(slurp)" - | wl-copy

# Volume & brightness (handled by DMS or swayosd if you want)
bind=none,XF86AudioRaiseVolume,spawn,pamixer -i 5
bind=none,XF86AudioLowerVolume,spawn,pamixer -d 5
bind=none,XF86AudioMute,spawn,pamixer -t
bind=none,XF86MonBrightnessUp,spawn,brightnessctl s +5%
bind=none,XF86MonBrightnessDown,spawn,brightnessctl s 5%-
EOF

# config.conf – clean, no blur, nice animations
cat << 'EOF' > ~/.config/mango/config.conf
# Effects
blur=0
shadows=1
shadow_only_floating=1
border_radius=8
focused_opacity=1.0
unfocused_opacity=0.9

# Animations
animations=1
animation_type_open=zoom
animation_type_close=slide
animation_duration_open=350
animation_duration_close=350

# Layout
new_is_master=1
default_mfact=0.55
default_nmaster=1
scroller_default_proportion=0.75
scroller_proportion_preset=0.5,0.75,1.0

# Gaps & borders
gappih=6
gappiv=6
gappoh=16
gappov=16
borderpx=3
rootcolor=0x1e1e2eff
focuscolor=0x89b4faff
bordercolor=0x313244ff

# Misc
xwayland_persistence=1
sloppyfocus=1
warpcursor=1
cursor_size=24
cursor_theme=Bibata-Modern-Ice

# Load sub-configs
source=~/.config/mango/env.conf
source=~/.config/mango/bind.conf
source=~/.config/mango/rule.conf
EOF

# env.conf
cat << 'EOF' > ~/.config/mango/env.conf
env=XCURSOR_SIZE,24
env=XCURSOR_THEME,Bibata-Modern-Ice
env=QT_QPA_PLATFORMTHEME,qt5ct
env=QT_WAYLAND_FORCE_DPI,140
env=QT_QPA_PLATFORM,wayland
EOF

# rule.conf – only English-relevant rules
cat << 'EOF' > ~/.config/mango/rule.conf
# General floating dialogs
windowrule=isfloating:1,appid:xdg-desktop-portal-gtk

# Screenshot tool
windowrule=isoverlay:1,appid:^com.gabm.satty$

# Chrome gets tag 1, etc.
windowrule=tags:1,appid:Google-chrome
windowrule=tags:2,appid:ghostty

# Make mpv opaque
windowrule=unfocused_opacity:1.0,focused_opacity:1.0,appid:^mpv$
EOF

# Basic placeholder scripts (won't be used if DMS handles volume/brightness)
mkdir -p ~/.config/mango/scripts
for s in volume.sh brightness.sh; do
    touch ~/.config/mango/scripts/"$s"
    chmod +x ~/.config/mango/scripts/"$s"
done

echo "Setup complete!"
echo "→ Run 'mangowc' from a TTY to start"
echo "→ Add to ~/.bash_profile for auto-start:"
echo
echo "if [[ \$(tty) = /dev/tty1 ]]; then"
echo "    exec mangowc"
echo "fi"
echo
echo "Everything is now clean, English-only, and fully DMS-driven."
