# APQ8039 is the Wi-Fi-only MSM8939 variant. Use the upstream family selector.
TARGET_QCOM_SOC := msm8939
TARGET_INITIAL_BRINGUP := false
TARGET_HAS_BATTERY := true
TARGET_HEALTH_HAL := default-aidl
TARGET_MINIGBM_PLATFORM := msm
TARGET_GRAPHICS_VULKAN :=
TARGET_BLUETOOTH_HAL :=
TARGET_HAS_VIBRATOR := false
PRODUCT_IS_GO := true
include device/mainline/qcom-common/optional/options.mk
ifneq ($(TARGET_QCOM_SOC_FAMILY),msm8916)
$(error XR6P10 requires the MSM8939 mapping in mainline/qcom-common)
endif

# Use the common HALs without qcom-common's unconditional Vulkan property,
# modem services, writable persist overlay or generic remoteproc startup.
include device/mainline/common/mainline_common.mk
PRODUCT_PACKAGES := $(filter-out android.hardware.usb.host.prebuilt.xml,$(PRODUCT_PACKAGES))
PRODUCT_SOONG_NAMESPACES += device/mainline/qcom-common hardware/mainline/qcom
$(call soong_config_set,mainline_qcom_common_soc,primary_audio_policy_configuration_variant,msm8916)
$(call soong_config_set,tinyhal,out_rate_default,48000)
$(call soong_config_set,tinyhal,in_rate_default,48000)
PRODUCT_PACKAGES += \
    mainline_qcom-common_soc_phony \
    linux_firmware_qcom-a420 \
    mainline_qcom-common_symlink_persist_firmware_wlan_prima_WCNSS_qcom_wlan_nv.bin \
    fstab.xr6p10 \
    fstab.xr6p10.ramdisk

PRODUCT_COPY_FILES += \
    device/vizio/XR6P10/init.xr6p10.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/hw/init.xr6p10.rc

TARGET_SCREEN_WIDTH := 1080
TARGET_SCREEN_HEIGHT := 1920
TARGET_BOOTANIMATION_HALF_RES := true
PRODUCT_AAPT_PREF_CONFIG := xxhdpi
PRODUCT_VENDOR_PROPERTIES += \
    ro.sf.lcd_density=400 \
    ro.hwui.renderer=skiagl
