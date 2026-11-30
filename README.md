# OrangeFox device tree for the Samsung Galaxy A10s (SM-A107F/M)

| | |
|--:|:--|
| SoC | MediaTek MT6762 (Helio P22), platform `mt6765` |
| Stock | Android 11, `A107MUBS6CWD3` (binary 6), kernel 4.19 |
| Recovery | OrangeFox `fox_12.1`, arm64, 32 MiB recovery partition |

## Kernel

`prebuilt/Image.gz` is built from
[android_kernel_samsung_a10s](https://github.com/GabrielNeugebauer/android_kernel_samsung_a10s)
branch `17.0`, commit `dfac7c12bb77`, `a10s_defconfig`, AOSP clang r383902 with LLVM binutils.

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
- Data decryption (FBE v1, Trustonic keymaster 3.0) is not enabled yet.
