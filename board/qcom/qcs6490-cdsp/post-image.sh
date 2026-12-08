#!/bin/sh
# SPDX-License-Identifier: BSD-3-Clause
#
# Assemble the artifacts of the QCS6490 CDSP workflow:
#
#   vmlinux, initrd, qcs6490-cdsp.dtb   the three pieces, on their own (the
#                                       DTB can be loaded independently, with
#                                       QEMU's -dtb, to override the one in
#                                       cdsp.elf)
#   cdsp.elf   minivm (the hypervisor), vmlinux, the DTB and the initramfs in
#              one image, combined with the kernel tree's
#              scripts/hexagon/mkheximg: what QEMU can load
#   cdsp.mbn   the same, "signed" by qtestsign: the hash segment and a dummy
#              certificate chain are added, for a remote processor loader
#
# Argument 1 is the images directory (from Buildroot), and argument 2, from
# BR2_ROOTFS_POST_SCRIPT_ARGS, is qtestsign's MBN header version, which depends
# on the chipset.
#
# qtestsign does not generate a real signature: cdsp.mbn only works on devices
# that have firmware secure boot disabled.

set -eu

images_dir=$1
mbn_version=${2:?qtestsign MBN header version (BR2_ROOTFS_POST_SCRIPT_ARGS)}
build_dir=$(dirname "$images_dir")/build
linux_dir=$(find "$build_dir" -maxdepth 1 -name 'linux-*' -type d \
	-exec test -f '{}/vmlinux' ';' -printf '%T@ %p\n' | sort -rn | head -n 1 | cut -d' ' -f2-)

if [ -z "$linux_dir" ]; then
	echo "qcs6490-cdsp: cannot locate the Linux build directory" >&2
	exit 1
fi

cp -f "$linux_dir/vmlinux" "$images_dir/vmlinux"
cp -f "$images_dir/rootfs.cpio.gz" "$images_dir/initrd"

if [ ! -f "$images_dir/qcs6490-cdsp.dtb" ]; then
	echo "qcs6490-cdsp: missing $images_dir/qcs6490-cdsp.dtb" >&2
	exit 1
fi

python=${HOST_DIR}/bin/python3
qtestsign=${HOST_DIR}/bin/qtestsign.py
mkheximg=$linux_dir/scripts/hexagon/mkheximg
for f in "$python" "$qtestsign" "$mkheximg" "$images_dir/minivm"; do
	if [ ! -f "$f" ]; then
		echo "qcs6490-cdsp: $f not found" >&2
		exit 1
	fi
done

# The kernel runs from the start of the memory node of qcs6490-cdsp.dts, which
# is also where minivm looks for the guest: mkheximg's own default for the load
# address (0xa0000000) is for the other CDSPs.
linux_addr=0xa1000000

# Put the device tree just after the kernel's memory, not where mkheximg would
# (see the helper).
dtb_addr=$("$python" "$(dirname "$0")/../common/kernel-dtb-addr.py" \
	"$linux_dir/vmlinux" "$linux_addr")

"$python" "$mkheximg" \
	--output "$images_dir/cdsp.elf" \
	--h2 "$images_dir/minivm" \
	--linux "$images_dir/vmlinux" \
	--linux-addr "$linux_addr" \
	--dtb "$images_dir/qcs6490-cdsp.dtb" \
	--dtb-addr "$dtb_addr" \
	--initramfs "$images_dir/rootfs.cpio.gz"

"$qtestsign" \
	--version "$mbn_version" \
	--output "$images_dir/cdsp.mbn" \
	cdsp "$images_dir/cdsp.elf"
