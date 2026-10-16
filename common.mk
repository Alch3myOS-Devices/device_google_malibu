#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#
# Shared product configuration for the malibu family; the including product
# makefile must set DEVICE_PATH, VENDOR_PATH and DEVICE_CODENAME.

MALIBU_PATH := device/google/malibu

# Two logical slots by default, so the eSIM is mapped on a clean install.
PRODUCT_SYSTEM_PROPERTIES += \
    persist.radio.multisim.config=dsds

# A/B
AB_OTA_POSTINSTALL_CONFIG += \
    RUN_POSTINSTALL_system=true \
    POSTINSTALL_PATH_system=system/bin/otapreopt_script \
    FILESYSTEM_TYPE_system=ext4 \
    POSTINSTALL_OPTIONAL_system=true

AB_OTA_PARTITIONS += \
    boot \
    dtbo \
    init_boot \
    product \
    system \
    system_dlkm \
    system_ext \
    vbmeta \
    vbmeta_system \
    vbmeta_vendor \
    vendor \
    vendor_boot \
    vendor_dlkm \
    vendor_kernel_boot

# The touch service lives in a soong namespace, hence the declaration.
PRODUCT_SOONG_NAMESPACES += \
    hardware/google/pixel

PRODUCT_PACKAGES += \
    vendor.lineage.health-service.default \
    vendor.lineage.powershare-service.default \
    vendor.lineage.touch-service.pixel

PRODUCT_PACKAGES += \
    otapreopt_script \
    update_engine \
    update_engine_sideload \
    update_verifier

# Recovery rides in the stock vendor_boot, so nothing assigns recovery_fstab and the
# OTA package would not be built.
PRODUCT_BUILD_GENERIC_OTA_PACKAGE := true

# Installed under the plain name, matched to stock by the version each file declares.

# Hardware capability declarations, stock's own set minus what handheld_core_hardware
# already covers. The family differences (UWB off cubs, the hinge on the fold) are
# declared by the device trees.
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.biometrics.face.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/permissions/android.hardware.biometrics.face.xml

# NFC

PRODUCT_PACKAGES += \
    com.android.nfc_extras

# IMS; without ImsStack nothing implements ImsService and voice calls never register.
PRODUCT_PACKAGES += \
    ImsStack \
    Iwlan

# wpa_supplicant.conf is the template the supplicant copies to /data; without it
# addStaInterface fails and wifi never turns on.
PRODUCT_PACKAGES += \
    hostapd \
    wpa_supplicant \
    wpa_supplicant.conf

# The default KeyMint is what FBE key derivation goes through; the sensors multihal
# is the only sensors provider.
PRODUCT_PACKAGES += \
    android.hardware.security.keymint-service.rust.trusty \
    android.hardware.gatekeeper-service.trusty \
    android.hardware.security.secretkeeper.trusty \
    android.hardware.sensors-service.multihal \
    android.hardware.drm-service.clearkey

# The system_ext declaration names this jar, so it has to be installed too.
PRODUCT_PACKAGES += \
    com.android.extensions.computercontrol

# Decides which LPA serves where GMS is absent.
PRODUCT_PACKAGES += \
    EuiccPolicy

# EuiccGoogle is presigned, so it cannot pick up a signature|privileged permission
# by signature; with privapp enforcement the first missing entry throws on boot.
PRODUCT_COPY_FILES += \
    $(MALIBU_PATH)/permissions/privapp-permissions-google-euicc.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/permissions/privapp-permissions-google-euicc.xml \
    $(MALIBU_PATH)/permissions/privapp-permissions-google-carrier.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/permissions/privapp-permissions-google-carrier.xml

# WfcActivation; its allowlist shares the carrier file with CarrierSettings.
PRODUCT_COPY_FILES += \
    $(MALIBU_PATH)/permissions/hidden-api-whitelist-com.google.android.wfcactivation.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/sysconfig/hidden-api-whitelist-com.google.android.wfcactivation.xml \
    $(MALIBU_PATH)/permissions/default-permissions-com.google.android.wfcactivation.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/default-permissions/default-permissions-com.google.android.wfcactivation.xml

# stargate and SCONE; stock keeps these in GMS-wide lists this build does not carry.
PRODUCT_COPY_FILES += \
    $(MALIBU_PATH)/permissions/sysconfig-google-satellite.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/sysconfig/sysconfig-google-satellite.xml \
    $(MALIBU_PATH)/permissions/privapp-permissions-google-scone.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/permissions/privapp-permissions-google-scone.xml \
    $(MALIBU_PATH)/permissions/hidden-api-whitelist-com.google.android.apps.scone.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/sysconfig/hidden-api-whitelist-com.google.android.apps.scone.xml

# Pixel WiFi and IMS media framework resource overlays (config_wifi* capabilities and
# IMS media tuning), ported from the stock grizzly overlays. Shared by the family;
# the modules live in rro_overlays/.
PRODUCT_PACKAGES += \
    PixelWifiOverlay2026 \
    PixelImsMediaServiceOverlay

# Stock values for the eSIM, media, NFC, APN, terminal and tethering modules, and
# framework values from overlays our build doesn't ship. Identical across the
# family; ported from ExpressiveOS's kodiak and grizzly trees.
PRODUCT_PACKAGES += \
    EuiccSupportPixelOverlayMalibu \
    FrameworkResOverlayMalibu \
    MediaProviderOverlayMalibu \
    NfcOverlayMalibu \
    PixelUwbOverlayPKK4 \
    TelephonyProviderOverlayMalibu \
    TerminalOverlayMalibu \
    TetheringOverlayMalibu

PRODUCT_PACKAGES += \
    android.hardware.secure_element-service.thales

# The LPA where GMS is absent; lower intent-filter priority than Google's.
PRODUCT_PACKAGES += \
    OpenEUICC

# eSIM
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.telephony.euicc.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/permissions/android.hardware.telephony.euicc.xml \
    frameworks/native/data/etc/android.hardware.telephony.euicc.mep.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/permissions/android.hardware.telephony.euicc.mep.xml

# The camera HAL's apex namespace sees only what this grants; the blob list drops
# stock's copy, and public.libraries.txt does not cover an apex namespace.
PRODUCT_VENDOR_LINKER_CONFIG_FRAGMENTS += $(MALIBU_PATH)/linker.config.json

# Vendor AIDs
TARGET_FS_CONFIG_GEN += $(MALIBU_PATH)/config.fs

# Four stock fragments are merged here rather than installed separately, because the
# module names are taken by HALs the tree builds itself and VINTF metadata cannot
# go through PRODUCT_COPY_FILES.

# The manifest declares vendor HALs no AOSP framework matrix knows about.
DEVICE_FRAMEWORK_COMPATIBILITY_MATRIX_FILE += \
    $(MALIBU_PATH)/vintf/radio_framework_matrix_system_ext.xml \
    $(MALIBU_PATH)/vintf/aocx_framework_matrix_system_ext.xml \
    $(MALIBU_PATH)/vintf/camera_interference_avoidance_framework_matrix_system_ext.xml \
    $(MALIBU_PATH)/vintf/imageprocessing_hal_framework_matrix_system_ext.xml

DEVICE_PRODUCT_COMPATIBILITY_MATRIX_FILE += \
    $(MALIBU_PATH)/vintf/device_framework_matrix_product.xml

# CONFIG_SYSVIPC and IP6_NF_NAT deviate from the FCM 202504 requirements, so the
# OTA kernel check cannot pass; it gates GMS compliance, not function.
PRODUCT_OTA_ENFORCE_VINTF_KERNEL_REQUIREMENTS := false

# Dynamic partitions
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# generic_ramdisk and compression_with_xor supply what a soc-common tree would.
$(call inherit-product, $(SRC_TARGET_DIR)/product/generic_ramdisk.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota/compression_with_xor.mk)

PRODUCT_VIRTUAL_AB_COMPRESSION_METHOD := lz4
PRODUCT_VIRTUAL_AB_COW_VERSION := 3

# Recovery; the device rc installs under the codename init imports it by.

# Recovery runs with /vendor unmounted, so the USB PHY firmware has to be in the
# ramdisk or there is no adb and no sideload.

PRODUCT_PACKAGES += \
    android.hardware.fastboot@1.1-impl.pixel

# Stock's fstab with ext4 entries added for system_ext and product.

# vndservicemanager: with no context manager on /dev/vndbinder, citadeld and the
# citadel strongbox keymint never register and keystore2 will not continue.
PRODUCT_PACKAGES += \
    vndservicemanager \
    rebalance_interrupts-vendor

# The off-mode charger's battery images, which the stock health service reads from
# /vendor/etc/res/images/charger. The blob list skips stock's copies.
PRODUCT_PACKAGES += \
    charger_res_images_vendor

# Built from source; blob copies collide with the tree's modules.
PRODUCT_PACKAGES += \
    android.hidl.allocator@1.0-service \
    userdata_alias_remove

# Google app props, set only when a GApps package is installed; see the header
# in that file.
PRODUCT_COPY_FILES += \
    $(MALIBU_PATH)/google-props.rc:$(TARGET_COPY_OUT_PRODUCT)/etc/init/google-props.rc

# APNS
PRODUCT_COPY_FILES += device/sample/etc/apns-full-conf.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/apns-conf.xml

# Properties
TARGET_PRODUCT_PROP += device/google/malibu/product.prop

# Android System Intelligence & stock Pixel default permissions
PRODUCT_PACKAGES += \
    AmbientCueOverlay

PRODUCT_COPY_FILES += \
    $(MALIBU_PATH)/permissions/allowlist_com.google.android.as_malibu.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/sysconfig/allowlist_com.google.android.as_malibu.xml \
    $(MALIBU_PATH)/permissions/default-permissions-malibu.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/default-permissions/default-permissions-malibu.xml

# Recovery packages normally pulled by base_vendor.mk (omitted with prebuilt vendor.img)
PRODUCT_PACKAGES += \
    adbd.recovery \
    cgroups.recovery.json \
    charger.recovery \
    init_second_stage.recovery \
    ld.config.recovery.txt \
    linker.recovery \
    otacerts.recovery \
    recovery \
    servicemanager.recovery \
    shell_and_utilities_recovery \
    watchdogd.recovery

# Recovery USB IDs (vendor/build.prop is not read during vendor_boot build)
PRODUCT_VENDOR_PROPERTIES += \
    ro.recovery.usb.vid=18D1 \
    ro.recovery.usb.adb.pid=D001 \
    ro.recovery.usb.fastboot.pid=4EE0

# HIDL compatibility required by stock malibu vendor on API 37
PRODUCT_PACKAGES += \
    android.hidl.memory@1.0-impl \
    hwservicemanager

# Build pvmfw from source (prebuilt pvmfw is no longer allowed)
PRODUCT_BUILD_PVMFW_IMAGE := true
$(call inherit-product-if-exists, packages/modules/Virtualization/apex/product_packages.mk)

# Pixel 11 FaceEnroll & SCONE/Tycho system_ext configs
PRODUCT_COPY_FILES += \
    $(MALIBU_PATH)/configs/sysconfig/preinstalled-packages-faceenroll.xml:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/sysconfig/preinstalled-packages-faceenroll.xml

# HiLight, the light bar on the back: a Settings > System page for the stock
# Pixel settings that the Google app (Gemini) and NotificationAttentionHelper
# (calls from favorites) read, and the build flag for the favorites light.
PRODUCT_PACKAGES += \
    HiLight
PRODUCT_RELEASE_CONFIG_MAPS += \
    device/google/malibu/hilight/release/release_config_map.textproto

# Generic AOSP recovery & fastbootd packages (vendor.img is prebuilt)
PRODUCT_PACKAGES += \
    fastbootd
