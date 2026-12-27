#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
HERE="$PWD"
BR="$HERE/buildroot"
if [ ! -d "$BR/.git" ]; then
  git clone --depth 1 --branch 2025.02.12 https://gitlab.com/buildroot.org/buildroot.git "$BR"
fi
make -C "$BR" qemu_x86_64_defconfig
# Override the default kernel and root filesystem settings.
python3 - "$BR/.config" "$HERE" <<'PY'
import sys
p, here = sys.argv[1:]
s = open(p).read().splitlines()
values = {'BR2_LINUX_KERNEL_CUSTOM_VERSION':'y','BR2_LINUX_KERNEL_CUSTOM_VERSION_VALUE':'"4.9.337"','BR2_LINUX_KERNEL_USE_DEFCONFIG':'y','BR2_LINUX_KERNEL_DEFCONFIG':'"x86_64"','BR2_TARGET_ROOTFS_CPIO':'y','BR2_ROOTFS_OVERLAY':'"'+here+'/overlay"'}
keys = set(values) | {'BR2_LINUX_KERNEL_LATEST_VERSION','BR2_LINUX_KERNEL_CUSTOM_TARBALL','BR2_LINUX_KERNEL_CUSTOM_GIT','BR2_LINUX_KERNEL_USE_CUSTOM_CONFIG','BR2_LINUX_KERNEL_CUSTOM_CONFIG_FILE'}
s = [l for l in s if not any(l.startswith(k+'=') or l == '# '+k+' is not set' for k in keys)]
s += [k+'='+v for k,v in values.items()]
open(p,'w').write('\n'.join(s)+'\n')
PY
make -C "$BR" olddefconfig
make -C "$BR" -j"$(nproc)"
