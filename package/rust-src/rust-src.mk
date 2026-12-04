################################################################################
#
# rust-src
#
################################################################################

# The standard library sources, for building core and alloc with -Zbuild-std
# (e.g. for bare-metal targets that have no pre-built standard library). This
# must be the version of the Rust compiler in use: when updating it, keep it
# in sync with rust and rust-bin (utils/update-rust does).
RUST_SRC_VERSION = 1.99.1
RUST_SRC_SOURCE = rust-src-$(RUST_SRC_VERSION).tar.xz
RUST_SRC_SITE = https://static.rust-lang.org/dist
RUST_SRC_LICENSE = Apache-2.0 or MIT
RUST_SRC_LICENSE_FILES = LICENSE-APACHE LICENSE-MIT

# Installs to $(HOST_DIR)/lib/rustlib/src/rust/library, where cargo and rustc
# look for it.
define HOST_RUST_SRC_INSTALL_CMDS
	cd $(@D) && ./install.sh \
		--prefix=$(HOST_DIR) \
		--disable-ldconfig
endef

$(eval $(host-generic-package))
