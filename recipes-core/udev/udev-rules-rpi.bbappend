# 99-com.rules runs "chgrp -R gpio" and "chmod -R g=u" on /sys/class/gpio and
# on each gpio and pwm device in sysfs, for the deprecated sysfs GPIO
# interface. The SELinux policy doesn't allow udev to change the attributes of
# sysfs files, so on Sulka the rules only produce AVC denials on every boot.
#
# Remove those rules. The rules that set the group of the device nodes, such
# as /dev/gpiochip* and /dev/gpiomem, stay.
do_install:append() {
    rules=${D}${sysconfdir}/udev/rules.d/99-com.rules

    # Delete these lines.
    sed -i \
        -e '\|^SUBSYSTEM=="gpio", KERNEL=="gpiochip\*", ACTION=="add", PROGRAM="/bin/sh -c .chgrp -R gpio /sys/class/gpio |d' \
        -e '\|^SUBSYSTEM=="gpio", ACTION=="add", PROGRAM="/bin/sh -c .chgrp -R gpio /sys%p |d' \
        -e '\|^# PWM export results in a "change" action on the pwmchip device|d' \
        -e '\|^SUBSYSTEM=="pwm", ACTION!="remove", PROGRAM="/bin/sh -c .chgrp -R gpio /sys%p |d' \
        $rules

    if grep -q -E 'ch(grp|mod|own) -R .*/sys' $rules; then
        bbfatal "99-com.rules still changes sysfs attributes, update udev-rules-rpi.bbappend"
    fi
}
