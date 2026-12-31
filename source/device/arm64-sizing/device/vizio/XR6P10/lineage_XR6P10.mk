# Offline system sizing only. Do not package this product as a boot image or OTA.
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/generic_no_telephony.mk)
PRODUCT_TYPE := go
$(call inherit-product, vendor/lineage/config/common_mini_tablet_wifionly.mk)
$(call inherit-product, device/vizio/XR6P10/device.mk)

PRODUCT_NAME := lineage_XR6P10
PRODUCT_DEVICE := XR6P10
PRODUCT_BRAND := VIZIO
PRODUCT_MANUFACTURER := VIZIO
PRODUCT_MODEL := XR6P10

PRODUCT_USE_DYNAMIC_PARTITIONS := false
PRODUCT_BUILD_SYSTEM_IMAGE := true
PRODUCT_BUILD_VENDOR_IMAGE := false
PRODUCT_BUILD_BOOT_IMAGE := false
PRODUCT_BUILD_RECOVERY_IMAGE := false
PRODUCT_BUILD_USERDATA_IMAGE := false
PRODUCT_BUILD_CACHE_IMAGE := false
