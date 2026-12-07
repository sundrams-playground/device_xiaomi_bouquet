#
# Copyright (C) 2018-2019 The LineageOS Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

# Inherit from those products. Most specific first.
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/product_launched_with_o_mr1.mk)

# Project Infinity X
INFINITY_MAINTAINER := xyz-sundram
# Use MTK Smooth transitions when no system animation style is saved.
PERF_ANIM_OVERRIDE := true
# No Quick Tap (Columbus) sensor
TARGET_SUPPORTS_QUICK_TAP := false

# Inherit some common Project Infinity X stuff
# Debug builds: adb without authorization and enabled from first boot,
# so logs can be pulled from a device that does not finish booting.
ifneq ($(TARGET_BUILD_VARIANT),user)
WITH_ADB_INSECURE := true
PRODUCT_SYSTEM_EXT_PROPERTIES += persist.sys.usb.config=adb
endif

$(call inherit-product, vendor/infinity/config/common_full_phone.mk)
# Inherit the unified device configuration
$(call inherit-product, $(LOCAL_PATH)/device.mk)

PRODUCT_BRAND := Xiaomi
PRODUCT_DEVICE := bouquet
PRODUCT_MANUFACTURER := Xiaomi
PRODUCT_NAME := infinity_bouquet
PRODUCT_MODEL := Bouquet

PRODUCT_GMS_CLIENTID_BASE := android-xiaomi

TARGET_VENDOR_PRODUCT_NAME := bouquet

