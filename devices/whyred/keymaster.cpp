/*
**
** Copyright 2016, The Android Open Source Project
**
** Licensed under the Apache License, Version 2.0 (the "License");
** you may not use this file except in compliance with the License.
** You may obtain a copy of the License at
**
**     http://www.apache.org/licenses/LICENSE-2.0
**
** Unless required by applicable law or agreed to in writing, software
** distributed under the License is distributed on an "AS IS" BASIS,
** WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
** See the License for the specific language governing permissions and
** limitations under the License.
*/

#define LOG_TAG "android.hardware.keymaster@3.0-service"

#include <android/hardware/keymaster/3.0/IKeymasterDevice.h>

#include <hidl/HidlTransportSupport.h>
#include <log/log.h>

using android::hardware::keymaster::V3_0::IKeymasterDevice;
extern "C" IKeymasterDevice* HIDL_FETCH_IKeymasterDevice(const char* name);

int main() {
    android::hardware::configureRpcThreadpool(1, true);
    android::sp<IKeymasterDevice> service = HIDL_FETCH_IKeymasterDevice("default");
    if (!service || service->registerAsService("default") != android::OK) {
        ALOGE("Could not register the Whyred keymaster HAL");
        return 1;
    }
    android::hardware::joinRpcThreadpool();
    return 1;
}
