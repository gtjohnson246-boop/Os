#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
exec qemu-system-x86_64 -m 512 -kernel buildroot/output/images/bzImage -initrd buildroot/output/images/rootfs.cpio -append 'console=ttyS0 rdinit=/sbin/init' -nographic -no-reboot
