MAINLINE_QCOM_COMMON_SOC_PATH := device/mainline/qcom-common/soc/$(TARGET_QCOM_SOC_FAMILY)
include device/mainline/common/BoardConfigMainlineCommon.mk
include $(MAINLINE_QCOM_COMMON_SOC_PATH)/board.mk
ifneq ($(TARGET_ARCH):$(TARGET_2ND_ARCH),arm64:)
$(error XR6P10 sizing target requires core_64_bit_only)
endif

# Do not replace p20/p21 or package a generic msm8916 lk2nd.
TARGET_LK2ND_PLATFORM :=
TARGET_NO_BOOTLOADER := true
TARGET_NO_KERNEL := true
TARGET_NO_RECOVERY := true
AB_OTA_UPDATER := false
TARGET_BOARD_PLATFORM := qcom
ENABLE_VENDOR_RIL_SERVICE := false
BOARD_MESA3D_GALLIUM_DRIVERS := freedreno

# Retain the stock build.prop patch date as a conservative placeholder, not
# mainline/common's automatic platform date. Firmware remediation is unverified.
VENDOR_SECURITY_PATCH := 2017-01-01

TARGET_USERIMAGES_USE_EXT4 := true
TARGET_COPY_OUT_VENDOR := system/vendor
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 2684354560

# Match the ARM64 RAM probe, not the original ARM32 zImage offsets. No boot
# target until the Android kernel, data encryption and recovery plan are ready.
BOARD_MKBOOTIMG_ARGS := --kernel_offset 0x00080000 --ramdisk_offset 0x04000000 --tags_offset 0x03e00000
BOARD_KERNEL_CMDLINE := androidboot.hardware=xr6p10 $(MAINLINE_QCOM_SOC_ANDROIDBOOT_PARAMS) firmware_class.path=/vendor/firmware/
