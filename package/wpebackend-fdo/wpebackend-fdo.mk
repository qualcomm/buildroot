################################################################################
#
# wpebackend-fdo
#
################################################################################

WPEBACKEND_FDO_VERSION = 1.16.1
WPEBACKEND_FDO_SITE = https://wpewebkit.org/releases
WPEBACKEND_FDO_SOURCE = wpebackend-fdo-$(WPEBACKEND_FDO_VERSION).tar.xz
WPEBACKEND_FDO_INSTALL_STAGING = YES
WPEBACKEND_FDO_LICENSE = BSD-2-Clause
WPEBACKEND_FDO_LICENSE_FILES = COPYING
WPEBACKEND_FDO_DEPENDENCIES = libepoxy libglib2 libwpe wayland

# A narrowing conversion that only clang rejects.
ifeq ($(BR2_TOOLCHAIN_USES_CLANG),y)
WPEBACKEND_FDO_CXXFLAGS = $(TARGET_CXXFLAGS) -Wno-c++11-narrowing
endif

$(eval $(meson-package))
