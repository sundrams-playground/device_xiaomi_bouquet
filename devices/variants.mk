# SPDX-License-Identifier: Apache-2.0
# Device registry helpers. devices/variants.inc is the single list of devices;
# the first entry is the default when the device cannot be identified.
bouquet_registry := device/xiaomi/bouquet/devices/variants.inc
bouquet_devices := $(shell awk -F'"' '/^BOUQUET_DEVICE/ {print $$2}' $(bouquet_registry))
bouquet_aliases := $(shell awk -F'"' '/^BOUQUET_DEVICE/ && $$4 != "" {print $$4}' $(bouquet_registry))
