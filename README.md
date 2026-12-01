# OrangeFox device tree for the Samsung Galaxy A10s (SM-A107F/M)

| | |
|--:|:--|
| SoC | MediaTek MT6762 (Helio P22), platform `mt6765` |
| Stock | Android 11, `A107MUBS6CWD3` (binary 6), kernel 4.19 |
| Recovery | OrangeFox `fox_12.1`, arm64, 32 MiB recovery partition |

## Kernel

`prebuilt/Image.gz` is built from
[android_kernel_samsung_a10s](https://github.com/GabrielNeugebauer/android_kernel_samsung_a10s)
branch `17.0`, commit `c9743be7d398`, `a10s_defconfig`, AOSP clang r383902 with LLVM binutils.

`prebuilt/dtb.img` is the dt_table from the stock `A107MUBS6CWD3` boot image; its DTB matches the kernel's
`mt6765.dtb`. `prebuilt/dtbo.img` is the stock dtbo.

## Build

```sh
git clone https://gitlab.com/OrangeFox/sync.git && cd sync
./orangefox_sync.sh --branch 12.1 --path ~/fox_12.1
git clone https://github.com/GabrielNeugebauer/recovery_device_samsung_a10s -b fox_12.1 ~/fox_12.1/device/samsung/a10s
cd ~/fox_12.1
source build/envsetup.sh
source device/samsung/a10s/vendorsetup.sh
lunch twrp_a10s-eng
mka adbd recoveryimage
```

## Notes

- Samsung lk keeps a persistent reboot mode in `param` (+0x300200, 4 = recovery) that `reboot recovery` sets and
  nothing clears, so the phone keeps booting to recovery. `clear_reboot_mode.sh` resets it when the recovery starts.
- The recovery ramdisk is XZ-compressed (`Android.mk`), since gzip does not fit the 32 MiB partition.

## Decryption

`/data` uses FBE v1 (`aes-256-xts:aes-256-cts:v1`) with the stock Trustonic keymaster 3.0. The recovery is
64-bit and the stock vendor is 32-bit, so the ramdisk carries a 32-bit runtime for the vendor services:

| Path | Source |
|:--|:--|
| `vendor/` (mcDriverDaemon, keymaster 3.0, gatekeeper 1.0, TAs) | stock `A107MUBS6CWD3` vendor |
| `system/lib/` VNDK libs | AOSP `prebuilts/vndk/v30`, `arm64/arch-arm-armv8-a` (`android12L-release`) |
| `system/bin/linker`, `system/lib/` LLNDK libs (bionic, liblog, libcgrouprc, libvndksupport) | TrebleDroid 14 `arm32_binder64` GSI (`UQ1A.240205.004`) |

The services start from `runatboot.sh`, after OrangeFox has copied the installed system's
`ro.build.version.release` / `ro.build.version.security_patch`: keymaster 3.0 binds keys to these, and a
recovery reporting newer values would ask for key upgrades the ROM could not use.
