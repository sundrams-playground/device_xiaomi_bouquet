#!/usr/bin/env bash

(
    if command -v gettop >/dev/null 2>&1; then
        top=$(gettop)
    else
        top=$(CDPATH= cd -- "$(dirname -- "$0")/../../.." && pwd -P)
    fi
    if [ -z "$top" ]; then
        printf '%s\n' 'Bouquet: could not locate the Android source root.' >&2
        exit 1
    fi

    patch_dir="$top/device/xiaomi/bouquet/patches"
    pending=()
    for patch in \
        frameworks/base/honor-mtk-animation-default-before-setting-is-saved.patch \
        packages/apps/InfinitySuite/default-system-animation-style-to-mtk-smooth.patch \
        packages/apps/Launcher3/default-background-blur-to-zero.patch \
        packages/apps/Updater/use-bouquet-ota-feed.patch \
        vendor/infinity/use-bouquet-ota-feed-in-updater-overlay.patch
    do
        project=${patch%/*}
        repo="$top/$project"
        if ! prefix=$(git -C "$repo" rev-parse --show-prefix 2>/dev/null) || [ -n "$prefix" ]; then
            printf 'Bouquet: %s is missing or is not a Git project root. Sync the source tree and rerun setup.\n' "$project" >&2
            exit 1
        fi

        # A reverse check also recognizes patches already committed in the target.
        if git -C "$repo" apply --reverse --check "$patch_dir/$patch" >/dev/null 2>&1; then
            continue
        fi
        if ! git -C "$repo" apply --check "$patch_dir/$patch"; then
            printf 'Bouquet: could not apply %s. Resolve the conflict and rerun setup.\n' "$patch" >&2
            exit 1
        fi
        pending+=("$patch")
    done

    for patch in "${pending[@]}"; do
        if ! git -C "$top/${patch%/*}" apply "$patch_dir/$patch"; then
            printf 'Bouquet: could not apply %s. Rerun setup after resolving the error.\n' "$patch" >&2
            exit 1
        fi
        printf 'Bouquet: applied %s\n' "$patch"
    done
)
