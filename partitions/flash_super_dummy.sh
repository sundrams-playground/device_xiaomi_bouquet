#!/system/bin/sh
# Copyright (C) 2021 The PixelExperience Project
# SPDX-License-Identifier: Apache-2.0

set -eu
super=/dev/block/by-name/system
mount_point=/tmp/bouquet-super

mkdir -p "$mount_point"
if mount -o ro "$super" "$mount_point" 2>/dev/null; then
    echo "Detected stock /system, initializing the retrofit super partition"
    umount "$mount_point"
    dd if=/tmp/super_dummy.img of="$super"
fi
rmdir "$mount_point"
