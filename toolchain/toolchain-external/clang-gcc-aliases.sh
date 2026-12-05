#!/bin/sh
# Create <prefix>-{gcc,g++,c++,cpp} trampolines to the clang drivers.
# Usage: clang-gcc-aliases.sh <host-bin-dir> <tool-prefix>
set -e

cd "$1"
prefix="$2"

alias_to() {
	name="${prefix}-$1"
	driver="${prefix}-$2"
	extra="$3"
	# Leave anything alone that is not one of our own trampolines.
	if [ -e "${name}" ] && ! grep -q "/${driver}\"" "${name}"; then
		return 0
	fi
	# clang hands languages it cannot compile (Ada, ...) to "gcc". That
	# resolves back to this trampoline, so bound the recursion.
	cat > "${name}.new" <<EOF
#!/bin/sh
depth=\${BR_CLANG_GCC_ALIAS_DEPTH:-0}
if [ "\$depth" -ge 3 ]; then
	echo "\$0: clang re-invoked itself (unsupported source language?)" >&2
	exit 1
fi
BR_CLANG_GCC_ALIAS_DEPTH=\$((depth + 1))
export BR_CLANG_GCC_ALIAS_DEPTH
exec "\$(dirname "\$0")/${driver}" ${extra} "\$@"
EOF
	chmod 0755 "${name}.new"
	mv -f "${name}.new" "${name}"
}

alias_to gcc clang ""
alias_to g++ clang++ ""
alias_to c++ clang++ ""
alias_to cpp clang "-E"

# binutils equivalents the toolchain ships only under their llvm-* names.
tooldir="$3"
# CMake looks for <prefix>-llvm-ar and <prefix>-llvm-ranlib next to clang.
for pair in strings:llvm-strings addr2line:llvm-addr2line c++filt:llvm-cxxfilt \
		llvm-ar:llvm-ar llvm-ranlib:llvm-ranlib; do
	name="${prefix}-${pair%%:*}"
	tool="${tooldir}/${pair#*:}"
	if [ ! -e "${name}" ] && [ -x "${tool}" ]; then
		ln -s "${tool}" "${name}"
	fi
done
