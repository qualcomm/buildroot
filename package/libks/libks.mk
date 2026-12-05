################################################################################
#
# libks
#
################################################################################

LIBKS_VERSION = 2.0.11
LIBKS_SITE = $(call github,signalwire,libks,v$(LIBKS_VERSION))
LIBKS_LICENSE = MIT
LIBKS_LICENSE_FILES = copyright
LIBKS_INSTALL_STAGING = YES
LIBKS_DEPENDENCIES = openssl util-linux

# clang for Hexagon has no libatomic; its atomics need no library.
ifeq ($(BR2_hexagon),y)
define LIBKS_NO_LIBATOMIC
	$(SED) 's/PUBLIC rt atomic)/PUBLIC rt)/' $(@D)/CMakeLists.txt
endef
LIBKS_POST_PATCH_HOOKS += LIBKS_NO_LIBATOMIC
endif

$(eval $(cmake-package))
