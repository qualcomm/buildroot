#!/bin/bash
#
# Post-image script of the qcom_*_cdsp0 defconfigs.
#
# Combines the Hexagon VM hypervisor (minivm), the Linux kernel (vmlinux), the
# device tree blob and the initramfs into one image with the kernel tree's
# scripts/hexagon/mkheximg, and "signs" it with qtestsign:
#
#   cdsp.elf  the combined image: the ELF that QEMU can load (-kernel/-bios)
#   cdsp.mbn  the same, with the hash segment and the dummy certificate chain
#             that qtestsign adds, for a remote processor loader
#
# The device tree blob is also left, on its own, in the images directory (the
# kernel package installs it there): QEMU can load it independently, with its
# -dtb option, to override the one in the image.
#
# Argument 1 is the images directory (from Buildroot), and argument 2, from
# BR2_ROOTFS_POST_SCRIPT_ARGS, is qtestsign's MBN header version, which depends
# on the chipset.
#
# qtestsign does not generate a real signature: cdsp.mbn only works on devices
# that have firmware secure boot disabled.

set -eu

IMAGES_DIR="$1"
MBN_VERSION="${2:?qtestsign MBN header version (BR2_ROOTFS_POST_SCRIPT_ARGS)}"

# Values from the Buildroot configuration, so that this script is shared and
# the defconfigs remain the only place they are chosen.
config_value() {
	sed -n "s/^$1=\"\\(.*\\)\"\$/\\1/p" "${BR2_CONFIG}"
}

linux_version="$(config_value BR2_LINUX_KERNEL_CUSTOM_REPO_VERSION)"
dts_name="$(config_value BR2_LINUX_KERNEL_INTREE_DTS_NAME)"
dts_name="${dts_name%% *}"	# the first one, if there are several

if [ -z "${linux_version}" ] || [ -z "${dts_name}" ]; then
	echo "$0: need BR2_LINUX_KERNEL_CUSTOM_REPO_VERSION and" \
	     "BR2_LINUX_KERNEL_INTREE_DTS_NAME" >&2
	exit 1
fi

python="${HOST_DIR}/bin/python3"
qtestsign="${HOST_DIR}/bin/qtestsign.py"
mkheximg="${BUILD_DIR}/linux-${linux_version}/scripts/hexagon/mkheximg"
hypervisor="${IMAGES_DIR}/minivm"
kernel="${IMAGES_DIR}/vmlinux"
dtb="${IMAGES_DIR}/${dts_name}.dtb"
initramfs="${IMAGES_DIR}/rootfs.cpio.gz"

for f in "${python}" "${qtestsign}" "${mkheximg}" "${hypervisor}" "${kernel}" "${dtb}" "${initramfs}"; do
	if [ ! -f "${f}" ]; then
		echo "$0: ${f} not found" >&2
		exit 1
	fi
done

# Where to put the device tree: just after the kernel's memory (see the helper
# for why mkheximg's own default is not good). The kernel is loaded at its
# PHYS_OFFSET, mkheximg's --linux-addr default.
LINUX_ADDR=0xa0000000
dtb_addr="$("${python}" "$(dirname "$0")/../common/kernel-dtb-addr.py" \
	"${kernel}" "${LINUX_ADDR}")"

"${python}" "${mkheximg}" \
	--output "${IMAGES_DIR}/cdsp.elf" \
	--h2 "${hypervisor}" \
	--linux "${kernel}" \
	--linux-addr "${LINUX_ADDR}" \
	--dtb "${dtb}" \
	--dtb-addr "${dtb_addr}" \
	--initramfs "${initramfs}"

"${qtestsign}" \
	--version "${MBN_VERSION}" \
	--output "${IMAGES_DIR}/cdsp.mbn" \
	cdsp "${IMAGES_DIR}/cdsp.elf"
