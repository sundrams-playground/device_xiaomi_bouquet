# Copyright (C) 2009 The Android Open Source Project
# Copyright (c) 2011, The Linux Foundation. All rights reserved.
# Copyright (C) 2017-2020 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0

import common


def FullOTA_InstallBegin(info):
    # Retrofit dynamic partitions: initialize super over stock /system once.
    for name in ("super_dummy.img", "flash_super_dummy.sh"):
        common.ZipWriteStr(info.output_zip, name, info.input_zip.read("RADIO/" + name))
        info.script.AppendExtra(
            'assert(package_extract_file("%s", "/tmp/%s"));' % (name, name))
    info.script.AppendExtra(
        'assert(run_program("/sbin/sh", "/tmp/flash_super_dummy.sh") == "0");')
