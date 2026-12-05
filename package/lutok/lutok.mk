################################################################################
#
# lutok
#
################################################################################

LUTOK_VERSION = 0.4
LUTOK_SITE = https://github.com/jmmv/lutok/releases/download/lutok-$(LUTOK_VERSION)
LUTOK_INSTALL_STAGING = YES
LUTOK_DEPENDENCIES = host-pkgconf lua
# --without-atf disables the atf-based lutok tests
LUTOK_CONF_OPTS = --without-doxygen --without-atf
LUTOK_LICENSE = BSD-3-Clause
LUTOK_LICENSE_FILES = COPYING

# lutok uses std::auto_ptr.
ifeq ($(BR2_TOOLCHAIN_USES_CLANG),y)
LUTOK_CONF_ENV += CXXFLAGS="$(TARGET_CXXFLAGS) -D_LIBCPP_ENABLE_CXX17_REMOVED_AUTO_PTR"
endif

$(eval $(autotools-package))
