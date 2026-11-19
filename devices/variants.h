// SPDX-License-Identifier: Apache-2.0
#pragma once

#include <string_view>

namespace bouquet {
struct Device {
    const char* name;
    const char* alias;
    const char* model;
    const char* fingerprint;
};

inline constexpr Device devices[] = {
#define BOUQUET_DEVICE(name, alias, model, fingerprint) {name, alias, model, fingerprint},
#include "variants.inc"
#undef BOUQUET_DEVICE
};

inline const Device* find(std::string_view name) {
    if (name.empty()) return nullptr;
    for (const auto& device : devices) {
        if (name == device.name || name == device.alias) return &device;
    }
    return nullptr;
}

inline const Device* identify(std::string_view hardware, std::string_view product) {
    return find(hardware.empty() ? product : hardware);
}
}  // namespace bouquet
