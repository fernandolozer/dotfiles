#!/usr/bin/env bash
# Dark GTK look for the Hyprland session (Chrome, Slack, Firefox, GTK apps follow it through the portal).
# Runs on every Hyprland start; KDE puts its own light settings back when you log into Plasma.
gs() { gsettings set org.gnome.desktop.interface "$@"; }
gs color-scheme prefer-dark
gs gtk-theme    Breeze-Dark
gs icon-theme   Papirus-Dark
gs cursor-theme Adwaita
