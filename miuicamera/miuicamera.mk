# SPDX-License-Identifier: Apache-2.0

MIUI_CAMERA_CONFIG := $(DEVICE_PATH)/miuicamera
MIUI_CAMERA_VENDOR := vendor/xiaomi/bouquet/miuicamera

PRODUCT_SOONG_NAMESPACES += $(MIUI_CAMERA_VENDOR)

PRODUCT_PACKAGES += \
    MiuiCamera \
    MiuiCameraOverlay

# MiuiCamera reads /system/etc/device_features/$(Build.DEVICE).xml.
PRODUCT_COPY_FILES += \
    $(MIUI_CAMERA_CONFIG)/tulip.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/device_features/tulip.xml \
    $(MIUI_CAMERA_CONFIG)/whyred.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/device_features/whyred.xml \
    $(MIUI_CAMERA_CONFIG)/miuicamera-permissions.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/default-permissions/miuicamera-permissions.xml \
    $(MIUI_CAMERA_CONFIG)/privapp-permissions-miuicamera.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/permissions/privapp-permissions-miuicamera.xml \
    $(MIUI_CAMERA_CONFIG)/miuicamera-libraries.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/permissions/miuicamera-libraries.xml \
    $(MIUI_CAMERA_CONFIG)/public.libraries-xiaomi.txt:$(TARGET_COPY_OUT_SYSTEM)/etc/public.libraries-xiaomi.txt \
    $(MIUI_CAMERA_CONFIG)/miuicamera-hiddenapi-package-whitelist.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/sysconfig/miuicamera-hiddenapi-package-whitelist.xml \
    $(MIUI_CAMERA_VENDOR)/system/framework/cloud-common-runtime.jar:$(TARGET_COPY_OUT_SYSTEM)/framework/cloud-common-runtime.jar \
    $(MIUI_CAMERA_VENDOR)/system/framework/volley.jar:$(TARGET_COPY_OUT_SYSTEM)/framework/volley.jar \
    $(MIUI_CAMERA_VENDOR)/system/framework/zxing.jar:$(TARGET_COPY_OUT_SYSTEM)/framework/zxing.jar \
    $(call find-copy-subdir-files,*.ttf,$(MIUI_CAMERA_VENDOR)/vendor/camera/fonts,$(TARGET_COPY_OUT_VENDOR)/camera/fonts)

PRODUCT_SYSTEM_PROPERTIES += \
    ro.miui.notch=1 \
    persist.vendor.camera.privapp.list=com.android.camera \
    camera.aux.packagelist=com.google.android.GoogleCamera,com.android.camera,org.codeaurora.snapcam \
    vendor.camera.aux.packagelist=com.android.camera,org.lineageos.aperture,org.lineageos.aperture.dev
