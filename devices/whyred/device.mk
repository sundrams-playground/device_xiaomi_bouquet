# SPDX-License-Identifier: Apache-2.0

PRODUCT_PACKAGES += \
    android.hardware.keymaster@3.0-service.bouquet \
    android.hardware.gatekeeper@1.0-service.bouquet \
    android.hardware.ir-service.lineage.xiaomi_sdm660

PRODUCT_COPY_FILES += \
    device/xiaomi/bouquet/devices/whyred/init.whyred.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/bouquet/whyred.rc

PRODUCT_PACKAGES += bouquet-whyred-blobs

# Init overlays the real feature declaration only on Whyred.
PRODUCT_COPY_FILES += \
    device/xiaomi/bouquet/devices/whyred/consumerir-placeholder.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.consumerir.xml \
    frameworks/native/data/etc/android.hardware.consumerir.xml:$(TARGET_COPY_OUT_VENDOR)/etc/bouquet/whyred/permissions/android.hardware.consumerir.xml
