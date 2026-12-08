# SPDX-License-Identifier: Apache-2.0

PRODUCT_PACKAGES += \
    android.hardware.keymaster@3.0-service.bouquet \
    android.hardware.gatekeeper@1.0-service.bouquet

PRODUCT_COPY_FILES += \
    device/xiaomi/bouquet/devices/whyred/init.whyred.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/bouquet/whyred.rc

PRODUCT_PACKAGES += bouquet-whyred-blobs
