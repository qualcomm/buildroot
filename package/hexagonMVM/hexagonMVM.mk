################################################################################
#
# Hexagon MiniVM
#
################################################################################

HEXAGONMVM_VERSION = 0.3.0
HEXAGONMVM_SOURCE = $(HEXAGONMVM_VERSION).tar.gz
HEXAGONMVM_SITE = $(call github,quic,hexagonMVM,v$(HEXAGONMVM_VERSION))

HEXAGONMVM_LICENSE = BSD-3-Clause
HEXAGONMVM_LICENSE_FILES = LICENSE

HEXAGONMVM_DEPENDENCIES =
HEXAGONMVM_INSTALL_IMAGES = YES

# CFLAGS is also used by the Makefile when linking the guest test binaries,
# hence -no-pie there too.
HEXAGONMVM_CFLAGS = -fno-pie -fno-pic -no-pie
HEXAGONMVM_LDFLAGS = $(TARGET_LDFLAGS) -no-pie

# The Makefile links with the compiler driver ($(CC)), so LD must not be
# overridden by TARGET_CONFIGURE_OPTS' bare linker: TARGET_LDFLAGS carry
# compiler-driver style -Wl, options. Recent clang defaults to static-pie
# for static links, but the VM image is a fixed-address non-PIE binary.
define HEXAGONMVM_BUILD_CMDS
	$(MAKE) $(TARGET_CONFIGURE_OPTS) LD="$(TARGET_CC)" LDFLAGS="$(HEXAGONMVM_LDFLAGS)" CFLAGS="$(HEXAGONMVM_CFLAGS)" -C $(@D) minivm
endef

define HEXAGONMVM_INSTALL_IMAGES_CMDS
	$(MAKE) $(TARGET_CONFIGURE_OPTS) LD="$(TARGET_CC)" LDFLAGS="$(HEXAGONMVM_LDFLAGS)" CFLAGS="$(HEXAGONMVM_CFLAGS)" bindir=$(BINARIES_DIR) -C $(@D) install
endef

$(eval $(generic-package))
