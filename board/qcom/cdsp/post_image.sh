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

# Where to put the device tree: just after the kernel's memory, which ends at
# its _end symbol. mkheximg's own default is based on the end of the last ELF
# segment, which is before _end: the DTB would be inside the kernel's .bss,
# which the kernel clears when it starts, before it reads the DTB ("Invalid
# device tree"). Addresses: the kernel is loaded at its PHYS_OFFSET (mkheximg's
# --linux-addr default, 0xa0000000) plus its offset in the ELF, and the page
# size is 64KB.
dtb_addr="$("${python}" - "${kernel}" <<'PYEOF'
import struct
import sys

PHYS_OFFSET = 0xa0000000
ALIGN = 0x10000

with open(sys.argv[1], 'rb') as f:
    elf = f.read()

(e_phoff, e_shoff) = struct.unpack_from('<II', elf, 28)
(e_phentsize, e_phnum, e_shentsize, e_shnum) = struct.unpack_from('<HHHH', elf, 42)

# The offset between the kernel's virtual and physical addresses.
va_to_pa = None
for i in range(e_phnum):
    (p_type, _, p_vaddr, p_paddr) = struct.unpack_from('<IIII', elf, e_phoff + i * e_phentsize)
    if p_type == 1 and (va_to_pa is None or p_vaddr < va_to_pa[0]):
        va_to_pa = (p_vaddr, p_vaddr - p_paddr)

end = None
for i in range(e_shnum):
    (_, sh_type, _, _, sh_offset, sh_size, sh_link, _, _, sh_entsize) = \
        struct.unpack_from('<IIIIIIIIII', elf, e_shoff + i * e_shentsize)
    if sh_type != 2:    # SHT_SYMTAB
        continue
    # sh_offset of the linked string table
    str_off = struct.unpack_from('<I', elf, e_shoff + sh_link * e_shentsize + 16)[0]
    for off in range(sh_offset, sh_offset + sh_size, sh_entsize):
        (st_name, st_value) = struct.unpack_from('<II', elf, off)
        name_at = str_off + st_name
        if elf[name_at:name_at + 5] == b'_end\0':
            end = st_value

if va_to_pa is None or end is None:
    sys.exit('no _end symbol or no PT_LOAD in ' + sys.argv[1])

end_pa = PHYS_OFFSET + end - va_to_pa[1]
print('0x%08x' % ((end_pa + ALIGN - 1) & ~(ALIGN - 1)))
PYEOF
)"

"${python}" "${mkheximg}" \
	--output "${IMAGES_DIR}/cdsp.elf" \
	--h2 "${hypervisor}" \
	--linux "${kernel}" \
	--dtb "${dtb}" \
	--dtb-addr "${dtb_addr}" \
	--initramfs "${initramfs}"

"${qtestsign}" \
	--version "${MBN_VERSION}" \
	--output "${IMAGES_DIR}/cdsp.mbn" \
	cdsp "${IMAGES_DIR}/cdsp.elf"
