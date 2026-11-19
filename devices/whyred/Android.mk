# SPDX-License-Identifier: Apache-2.0
LOCAL_PATH := $(call my-dir)
ifeq ($(TARGET_DEVICE),bouquet)
# Compile the AOSP factories into the Whyred services. Only the stock QTI
# providers should be discoverable by Tulip's passthrough services.
bouquet_interfaces := ../../../../../hardware/interfaces

include $(CLEAR_VARS)
LOCAL_MODULE := android.hardware.keymaster@3.0-service.bouquet
LOCAL_VENDOR_MODULE := true
LOCAL_MODULE_RELATIVE_PATH := hw
LOCAL_SRC_FILES := keymaster.cpp $(bouquet_interfaces)/keymaster/3.0/default/KeymasterDevice.cpp
LOCAL_SHARED_LIBRARIES := android.hardware.keymaster@3.0 libcrypto libhardware libhidlbase \
    libkeymaster_portable libkeymaster3device liblog libpuresoftkeymasterdevice libsoftkeymasterdevice libutils
include $(BUILD_EXECUTABLE)

include $(CLEAR_VARS)
LOCAL_MODULE := android.hardware.gatekeeper@1.0-service.bouquet
LOCAL_VENDOR_MODULE := true
LOCAL_MODULE_RELATIVE_PATH := hw
LOCAL_SRC_FILES := gatekeeper.cpp $(bouquet_interfaces)/gatekeeper/1.0/default/Gatekeeper.cpp
LOCAL_SHARED_LIBRARIES := android.hardware.gatekeeper@1.0 libhardware libhidlbase liblog libutils
include $(BUILD_EXECUTABLE)

include $(CLEAR_VARS)
LOCAL_MODULE := bouquet-whyred-blobs
LOCAL_MODULE_CLASS := ETC
LOCAL_MODULE_PATH := $(TARGET_OUT_VENDOR_ETC)/init/bouquet
LOCAL_MODULE_STEM := whyred-blobs.rc
LOCAL_PREBUILT_MODULE_FILE := $(call intermediates-dir-for,ETC,$(LOCAL_MODULE))/generated/whyred-blobs.rc
$(LOCAL_PREBUILT_MODULE_FILE): $(LOCAL_PATH)/../../proprietary-files-whyred.txt $(LOCAL_PATH)/../blob-mounts.awk
	$(hide) mkdir -p $(dir $@)
	$(hide) awk -v variant=whyred -f $(word 2,$^) $< > $@.tmp && mv $@.tmp $@
include $(BUILD_PREBUILT)
endif
