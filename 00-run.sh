#!/bin/bash -e
# Runs on the build machine. ROOTFS_DIR is the Pi's root filesystem being built.

# The aquarium page and a small launcher
install -d "${ROOTFS_DIR}/opt/aquarium"
install -m 644 files/ascii-aquarium.html "${ROOTFS_DIR}/opt/aquarium/ascii-aquarium.html"
install -m 755 files/aquarium-launch "${ROOTFS_DIR}/usr/local/bin/aquarium-launch"

# Start the aquarium with the desktop (labwc runs this file at login)
install -d "${ROOTFS_DIR}/etc/xdg/labwc"
touch "${ROOTFS_DIR}/etc/xdg/labwc/autostart"
if ! grep -q aquarium-launch "${ROOTFS_DIR}/etc/xdg/labwc/autostart"; then
  echo "/usr/local/bin/aquarium-launch &" >> "${ROOTFS_DIR}/etc/xdg/labwc/autostart"
fi

# Log in to the desktop automatically, and keep the screen awake
on_chroot <<CHROOT
SUDO_USER="${FIRST_USER_NAME}" raspi-config nonint do_boot_behaviour B4 || true
raspi-config nonint do_blanking 1 || true
CHROOT
