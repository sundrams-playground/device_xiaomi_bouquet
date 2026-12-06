/*
   Copyright (c) 2016, The CyanogenMod Project
   Copyright (c) 2019-2020, The LineageOS Project

   Redistribution and use in source and binary forms, with or without
   modification, are permitted provided that the following conditions are
   met:
    * Redistributions of source code must retain the above copyright
      notice, this list of conditions and the following disclaimer.
    * Redistributions in binary form must reproduce the above
      copyright notice, this list of conditions and the following
      disclaimer in the documentation and/or other materials provided
      with the distribution.
    * Neither the name of The Linux Foundation nor the names of its
      contributors may be used to endorse or promote products derived
      from this software without specific prior written permission.

   THIS SOFTWARE IS PROVIDED "AS IS" AND ANY EXPRESS OR IMPLIED
   WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES OF
   MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NON-INFRINGEMENT
   ARE DISCLAIMED.  IN NO EVENT SHALL THE COPYRIGHT OWNER OR CONTRIBUTORS
   BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR
   CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
   SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR
   BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY,
   WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE
   OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN
   IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
 */

#include <cstdlib>
#include <fstream>
#include <string>
#include <string.h>
#include <sys/sysinfo.h>
#include <unistd.h>

#include <android-base/properties.h>
#define _REALLY_INCLUDE_SYS__SYSTEM_PROPERTIES_H_
#include <sys/_system_properties.h>

#include "../devices/variants.h"
#include <android-base/logging.h>
#include "vendor_init.h"
#include "property_service.h"

char const *heapstartsize;
char const *heapgrowthlimit;
char const *heapsize;
char const *heapminfree;
char const *heapmaxfree;
char const *heaptargetutilization;

// lmkd (PSI mode) tuning
char const *lmk_thrashing_limit;
char const *lmk_thrashing_limit_decay;
char const *lmk_swap_free_low_percentage;
char const *lmk_psi_partial_stall_ms;

void check_device()
{
    struct sysinfo sys = {};

    sysinfo(&sys);
    const auto bytes = static_cast<unsigned long long>(sys.totalram) * sys.mem_unit;

    if (bytes > 5072ull * 1024 * 1024) {
        // 6GB: from - phone-xhdpi-6144-dalvik-heap.mk
        heapstartsize = "16m";
        heapgrowthlimit = "256m";
        heapsize = "512m";
        heaptargetutilization = "0.5";
        heapminfree = "8m";
        heapmaxfree = "32m";
        // Plenty of RAM: keep more cached apps (lmkd defaults)
        lmk_thrashing_limit = "100";
        lmk_thrashing_limit_decay = "10";
        lmk_swap_free_low_percentage = "10";
        lmk_psi_partial_stall_ms = "70";
    } else if (bytes > 3072ull * 1024 * 1024) {
        // 4GB: from - phone-xxhdpi-4096-dalvik-heap.mk
        heapstartsize = "8m";
        heapgrowthlimit = "256m";
        heapsize = "512m";
        heaptargetutilization = "0.6";
        heapminfree = "8m";
        heapmaxfree = "16m";
        lmk_thrashing_limit = "75";
        lmk_thrashing_limit_decay = "20";
        lmk_swap_free_low_percentage = "10";
        lmk_psi_partial_stall_ms = "90";
    } else {
        // 3GB: from - phone-xhdpi-2048-dalvik-heap.mk
        heapstartsize = "8m";
        heapgrowthlimit = "192m";
        heapsize = "512m";
        heaptargetutilization = "0.75";
        heapminfree = "512k";
        heapmaxfree = "8m";
        // Kill thrashing background apps earlier to keep the foreground smooth
        lmk_thrashing_limit = "50";
        lmk_thrashing_limit_decay = "30";
        lmk_swap_free_low_percentage = "15";
        lmk_psi_partial_stall_ms = "120";
    }
}

void property_override(char const prop[], char const value[], bool add = true)
{
    auto pi = (prop_info *) __system_property_find(prop);

    if (pi != nullptr) {
        __system_property_update(pi, value, strlen(value));
    } else if (add) {
        __system_property_add(prop, strlen(prop), value, strlen(value));
    }
}

namespace {

void set_device_identity() {
    const auto hardware = android::base::GetProperty("ro.boot.hwdevice", "");
    const auto product = android::base::GetProperty("ro.product.device", "");
    const auto* identity = bouquet::identify(hardware, product);
    property_override("ro.boot.bouquet_device", identity ? identity->name : "unknown");
    if (!identity) {
        LOG(ERROR) << "Unsupported Bouquet identity: hwdevice=" << hardware
                   << " product=" << product;
        return;
    }

    constexpr const char* partitions[] = {
        "", "odm.", "product.", "system.", "system_ext.", "vendor.",
    };
    for (const auto* partition : partitions) {
        const auto product = std::string("ro.product.") + partition;
        property_override((product + "device").c_str(), identity->name);
        property_override((product + "model").c_str(), identity->model);
        property_override((product + "marketname").c_str(), identity->model);
        property_override((product + "name").c_str(), identity->name);
        const auto fingerprint = std::string("ro.") + partition + "build.fingerprint";
        property_override(fingerprint.c_str(), identity->fingerprint);
    }
    property_override("ro.bootimage.build.fingerprint", identity->fingerprint);
}

}  // namespace

void vendor_load_properties()
{
    // libvintf selects the FPC extension manifest using the ODM SKU.
    if (android::base::GetProperty("ro.boot.fpsensor", "").compare(0, 3, "fpc") == 0) {
        property_override("ro.boot.product.hardware.sku", "fpc");
    }
    set_device_identity();
    check_device();

    property_override("dalvik.vm.heapstartsize", heapstartsize);
    property_override("dalvik.vm.heapgrowthlimit", heapgrowthlimit);
    property_override("dalvik.vm.heapsize", heapsize);
    property_override("dalvik.vm.heaptargetutilization", heaptargetutilization);
    property_override("dalvik.vm.heapminfree", heapminfree);
    property_override("dalvik.vm.heapmaxfree", heapmaxfree);

    property_override("ro.lmk.thrashing_limit", lmk_thrashing_limit);
    property_override("ro.lmk.thrashing_limit_decay", lmk_thrashing_limit_decay);
    property_override("ro.lmk.swap_free_low_percentage", lmk_swap_free_low_percentage);
    property_override("ro.lmk.psi_partial_stall_ms", lmk_psi_partial_stall_ms);
}
