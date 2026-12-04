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

# minivm (images/minivm, BR2_PACKAGE_HEXAGONMVM) boots the kernel that QEMU's
# "virt" machine is given with -kernel when it is given minivm with -bios, and
# it finds it at the guest entry address, 0xa0000000: the machine's device
# tree has no memory node and no hvm,guest-entry, so that is minivm's default,
# and the kernel works out its PHYS_OFFSET from where it runs.
#
# The "virt" machine loads an ELF at its physical addresses, which are
# relative to PHYS_OFFSET (0 for the first segment of vmlinux): without a
# load offset the kernel would be loaded at 0 and minivm would find nothing at
# the guest entry ("no guest image at the load address"). Make an ELF whose
# physical addresses are the real ones.
#
#   qemu-system-hexagon -M virt -m 4G -bios minivm -kernel vmlinux.minivm \
#       -append "console=ttyAMA0 mem=892M lpj=89124080 root=/dev/vda rw rootwait" \
#       -drive if=none,id=hd0,file=rootfs.ext2,format=raw \
#       -device virtio-blk-device,drive=hd0 -nographic -monitor none -serial stdio
GUEST_ENTRY=0xa0000000
OBJCOPY="${HOST_DIR}/bin/hexagon-unknown-linux-musl-objcopy"
if [[ -x "${OBJCOPY}" && -f "${IMAGES_DIR}/vmlinux" ]]; then
	"${OBJCOPY}" --change-section-lma "*+${GUEST_ENTRY}" \
		"${IMAGES_DIR}/vmlinux" "${IMAGES_DIR}/vmlinux.minivm"
fi
