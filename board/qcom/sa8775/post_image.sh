#!/bin/bash

# Buildroot's linux.mk only installs one kernel image format to
# BINARIES_DIR (selected via the BR2_LINUX_KERNEL_* choice, here
# vmlinux for qemu). The unstripped ELF vmlinux is still produced
# by the kernel build but never copied out; grab it too since it's
# needed for symbolicated debugging (gdb, addr2line) against the same
# build that produced vmlinux.

set -e

IMAGES_DIR="$1"
BUILD_DIR="$(dirname "${IMAGES_DIR}")/build"

# Stale build directories from earlier BR2_LINUX_KERNEL_CUSTOM_REPO_VERSION
# values (e.g. linux-hexagon-qemu-boot-14-july-2026) can linger alongside the
# current one, so picking the alphabetically-first 'linux-*' match is not
# reliable -- pick the one whose vmlinux was built most recently instead.
LINUX_DIR=$(find "${BUILD_DIR}" -maxdepth 1 -name 'linux-*' -type d -exec test -f '{}/vmlinux' ';' -printf '%T@ %p\n' | sort -rn | head -n1 | cut -d' ' -f2-)

if [[ -n "${LINUX_DIR}" && -f "${LINUX_DIR}/vmlinux" ]]; then
	cp -a "${LINUX_DIR}/vmlinux" "${IMAGES_DIR}/vmlinux"
fi

# Booting images/vmlinux on QEMU's "virt" machine.
#
# The physical addresses of vmlinux are offsets from the start of the kernel's
# RAM (0 for the first segment), and the kernel works out its PHYS_OFFSET from
# where it runs. QEMU adds the address the guest kernel goes to, 0xa0000000,
# when it loads the ELF, as it does for the Qualcomm DSP machines and as the
# Hexagon VM host firmware expects, so vmlinux is booted as it is. A kernel
# that is not an ELF, such as "objcopy -O binary vmlinux vmlinux.bin", is
# loaded as a flat image at the same address.
#
# minivm (images/minivm, BR2_PACKAGE_HEXAGONMVM) is the Hexagon VM host that
# boots the kernel QEMU is given with -kernel when it is given minivm with
# -bios. It enters the kernel at 0xa0000000, where the device tree has no
# memory node or hvm,guest-entry to say otherwise:
#
#   qemu-system-hexagon -M virt -m 4G -bios minivm -kernel vmlinux \
#       -append "console=ttyAMA0 mem=892M lpj=89124080 root=/dev/vda rw rootwait" \
#       -drive if=none,id=hd0,file=rootfs.ext2,format=raw \
#       -device virtio-blk-device,drive=hd0 -nographic -monitor none -serial stdio
#
# Or QEMU can be the Hexagon VM host itself, without any firmware:
#
#   qemu-system-hexagon -M virt,hvm=on -smp 4 -m 4G -kernel vmlinux \
#       -append "console=ttyAMA0 mem=892M lpj=89124080 root=/dev/vda rw rootwait" \
#       -drive if=none,id=hd0,file=rootfs.ext2,format=raw \
#       -device virtio-blk-device,drive=hd0 -nographic -monitor none -serial stdio
#
# Both need QEMU hexagon-sysemu-08-dec-2026 or later, which loads the kernel
# as described above, has hvm=on, and takes -dtb and -initrd on "virt", each
# replacing what the machine would have made. A QEMU from before that, such as
# hexagon-sysemu-07-dec-2026, loads the ELF at its addresses as they are and
# needs them shifted to 0xa0000000 first:
#
#   hexagon-unknown-linux-musl-objcopy --change-section-lma "*+0xa0000000" \
#       vmlinux vmlinux.minivm

# rootfs.qcow2: the root filesystem as a qcow2 image with room to grow.
#
# The ext2 filesystem is enlarged to ${HEXAGON_QCOW2_SIZE} (default 16G) and
# stored as qcow2, which keeps only the clusters that hold data, so the file
# stays about as big as the contents while the guest sees the whole disk:
#
#   qemu-system-hexagon -M virt,hvm=on ... \
#       -drive if=none,id=hd0,file=rootfs.qcow2,format=qcow2 \
#       -device virtio-blk-device,drive=hd0
#
# More space later: "qemu-img resize rootfs.qcow2 +8G", then grow the
# filesystem (e2fsck -f and resize2fs on a raw copy, or resize2fs from the
# guest where e2fsprogs is installed).
#
# qemu-img is not a Buildroot host tool; the one on PATH is used, and without
# one rootfs.qcow2 is not made.
qcow2_size="${HEXAGON_QCOW2_SIZE:-16G}"
e2fsck="${HOST_DIR}/sbin/e2fsck"
resize2fs="${HOST_DIR}/sbin/resize2fs"
if [[ ! -f "${IMAGES_DIR}/rootfs.ext2" ]]; then
	:
elif ! command -v qemu-img > /dev/null || [[ ! -x "${resize2fs}" ]]; then
	echo "post_image.sh: no qemu-img on PATH (or no host resize2fs), not making rootfs.qcow2" >&2
else
	raw="${IMAGES_DIR}/rootfs.grow.ext2"
	trap 'rm -f "${raw}"' EXIT
	cp --sparse=always "${IMAGES_DIR}/rootfs.ext2" "${raw}"
	truncate -s "${qcow2_size}" "${raw}"
	# e2fsck exits with 1 when it corrected something; resize2fs wants a
	# checked filesystem.
	rc=0
	"${e2fsck}" -fy "${raw}" > /dev/null || rc=$?
	if [[ "${rc}" -gt 1 ]]; then
		echo "post_image.sh: e2fsck failed (${rc}) on the rootfs" >&2
		exit 1
	fi
	"${resize2fs}" "${raw}" > /dev/null
	qemu-img convert -f raw -O qcow2 -c "${raw}" "${IMAGES_DIR}/rootfs.qcow2"
fi
