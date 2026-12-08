################################################################################
#
# Hexagon MiniVM
#
################################################################################

HEXAGONMVM_VERSION = 0.6.3
HEXAGONMVM_SITE = $(call github,quic,hexagonMVM,v$(HEXAGONMVM_VERSION))

HEXAGONMVM_LICENSE = BSD-3-Clause-Clear
HEXAGONMVM_LICENSE_FILES = LICENSE

HEXAGONMVM_INSTALL_IMAGES = YES
# minivm is firmware for the virtual machine, not something to run on the
# target: it is only installed in the images directory.
HEXAGONMVM_INSTALL_TARGET = NO

# minivm is a bare-metal (hexagon-unknown-none-elf) no_std program. That
# target has no pre-built standard library, so core and alloc are built from
# the rust-src sources (host-rust-src) with -Zbuild-std. cargo vendors the
# dependencies of that std workspace, besides minivm's own, when downloading,
# so rust-src is needed then; builds are offline.
HEXAGONMVM_DEPENDENCIES = toolchain host-rust-src
HEXAGONMVM_DOWNLOAD_DEPENDENCIES = host-rust-src

# cargo vendor needs the nightly cargo features used by the std workspace.
HEXAGONMVM_DL_ENV += __CARGO_TEST_CHANNEL_OVERRIDE_DO_NOT_USE_THIS=nightly
# The project's .cargo/config.toml (target-cpu, linker script, ...) is kept: -a.
HEXAGONMVM_DOWNLOAD_POST_PROCESS_OPTS += \
	-a \
	-s $(HOST_DIR)/lib/rustlib/src/rust/library/Cargo.toml

# The rust-src sources are unstable-feature code: RUSTC_BOOTSTRAP lets the
# stable compiler build them with -Zbuild-std.
#
# build.rs assembles minivm's .S files with the clang in CLANG, for the target
# of the build. The toolchain's clang is one for hexagon.
#
# libclang_rt.builtins for the bare-metal target provides the register
# save/restore helpers of the Hexagon calling convention (see build.rs); it is
# linked by build.rs from HEXAGON_CLANG_RT. The linker is the toolchain's lld.
HEXAGONMVM_CARGO_ENV = \
	__CARGO_TEST_CHANNEL_OVERRIDE_DO_NOT_USE_THIS=nightly \
	RUSTC_BOOTSTRAP=1 \
	CARGO_BUILD_TARGET=hexagon-unknown-none-elf \
	CLANG="$(TARGET_CC)" \
	CARGO_TARGET_HEXAGON_UNKNOWN_NONE_ELF_LINKER=$(notdir $(TARGET_CROSS))ld.lld \
	HEXAGON_CLANG_RT="$$($(TARGET_CC) --target=hexagon-unknown-none-elf -print-libgcc-file-name)"

# Where the image is built, see CARGO_BUILD_TARGET above.
HEXAGONMVM_BIN = target/hexagon-unknown-none-elf/release/minivm

define HEXAGONMVM_BUILD_CMDS
	cd $(@D) && \
	$(HOST_MAKE_ENV) \
		$(PKG_COMMON_CARGO_ENV) \
		$(HEXAGONMVM_CARGO_ENV) \
		cargo build \
			--offline \
			--release \
			--locked \
			-Zbuild-std=core,alloc \
			-Zbuild-std-features=compiler-builtins-mem
	$(TARGET_CROSS)objcopy -O binary \
		$(@D)/$(HEXAGONMVM_BIN) $(@D)/$(HEXAGONMVM_BIN).bin
endef

define HEXAGONMVM_INSTALL_IMAGES_CMDS
	$(INSTALL) -D -m 0755 $(@D)/$(HEXAGONMVM_BIN) $(BINARIES_DIR)/minivm
	$(INSTALL) -D -m 0755 $(@D)/$(HEXAGONMVM_BIN).bin $(BINARIES_DIR)/minivm.bin
endef

$(eval $(cargo-package))
