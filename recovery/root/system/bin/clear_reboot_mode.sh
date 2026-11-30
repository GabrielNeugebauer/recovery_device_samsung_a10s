#!/system/bin/sh
# Reset Samsung PARAM_REBOOT_MODE (param + 0x300200, 4 = recovery) to normal.
# Only touches the byte when the struct looks as expected: reboot mode 4 at +0x0
# and a debug level marker ("LO", "MI" or "HI") at +0x8.
param=/dev/block/platform/bootdevice/by-name/param
off=3146240

hdr=$(dd if="$param" bs=1 skip="$off" count=10 2>/dev/null | od -An -tx1 | tr -d ' \n')
mode=${hdr:0:2}
lvl=${hdr:16:4}

case "$lvl" in
    4c4f|4d49|4849) ;;
    *) exit 0 ;;
esac
[ "$mode" = "04" ] || exit 0

dd if=/dev/zero of="$param" bs=1 seek="$off" count=1 2>/dev/null
sync
