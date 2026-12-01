LOCAL_PATH := $(call my-dir)

ifeq ($(TARGET_DEVICE),a10s)
# AOSP 12.1 only compresses the recovery ramdisk with gzip or LZ4, which does not fit the
# 32 MiB partition. The kernel unpacks XZ (CRC32 check only); xz is not on the build's PATH.
$(PRODUCT_OUT)/ramdisk-recovery.img: COMPRESSION_COMMAND := /usr/bin/xz -C crc32 --lzma2=dict=32MiB -9 -T1
include $(call all-subdir-makefiles,$(LOCAL_PATH))
endif
