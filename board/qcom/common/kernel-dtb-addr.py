#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-only
#
# Print where a device tree can go just after the memory of a Hexagon kernel:
# the physical address of the kernel's _end symbol, rounded up to 64 KiB (the
# page size), for mkheximg's --dtb-addr.
#
# mkheximg's own default is based on the end of the last ELF segment, which is
# before _end: the DTB would be inside the kernel's .bss, which the kernel
# clears when it starts, before it reads the DTB ("Invalid device tree").
#
# usage: kernel-dtb-addr.py VMLINUX PHYS_OFFSET
#
# PHYS_OFFSET is where the kernel is loaded (mkheximg's --linux-addr): the
# physical addresses in the ELF are relative to it.

import struct
import sys

ALIGN = 0x10000


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__ and 'usage: %s VMLINUX PHYS_OFFSET' % sys.argv[0])
    phys_offset = int(sys.argv[2], 0)

    with open(sys.argv[1], 'rb') as f:
        elf = f.read()

    (e_phoff, e_shoff) = struct.unpack_from('<II', elf, 28)
    (e_phentsize, e_phnum, e_shentsize, e_shnum) = \
        struct.unpack_from('<HHHH', elf, 42)

    # The offset between the kernel's virtual and physical addresses.
    va_to_pa = None
    for i in range(e_phnum):
        (p_type, _, p_vaddr, p_paddr) = \
            struct.unpack_from('<IIII', elf, e_phoff + i * e_phentsize)
        if p_type == 1 and (va_to_pa is None or p_vaddr < va_to_pa[0]):
            va_to_pa = (p_vaddr, p_vaddr - p_paddr)

    end = None
    for i in range(e_shnum):
        (_, sh_type, _, _, sh_offset, sh_size, sh_link, _, _, sh_entsize) = \
            struct.unpack_from('<IIIIIIIIII', elf, e_shoff + i * e_shentsize)
        if sh_type != 2:    # SHT_SYMTAB
            continue
        # sh_offset of the linked string table
        str_off = struct.unpack_from(
            '<I', elf, e_shoff + sh_link * e_shentsize + 16)[0]
        for off in range(sh_offset, sh_offset + sh_size, sh_entsize):
            (st_name, st_value) = struct.unpack_from('<II', elf, off)
            name_at = str_off + st_name
            if elf[name_at:name_at + 5] == b'_end\0':
                end = st_value

    if va_to_pa is None or end is None:
        sys.exit('no _end symbol or no PT_LOAD in ' + sys.argv[1])

    end_pa = phys_offset + end - va_to_pa[1]
    print('0x%08x' % ((end_pa + ALIGN - 1) & ~(ALIGN - 1)))


if __name__ == '__main__':
    main()
