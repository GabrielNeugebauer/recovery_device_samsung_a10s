#!/system/bin/sh
# Run by OrangeFox after the system props override, before decryption.
setprop ctl.start mobicore
sleep 1
setprop ctl.start vendor.keymaster-3-0
setprop ctl.start vendor.gatekeeper-1-0
i=0
while [ "$(getprop init.svc.vendor.keymaster-3-0)" != running ] && [ $i -lt 20 ]; do
    sleep 0.25
    i=$((i + 1))
done
sleep 1
