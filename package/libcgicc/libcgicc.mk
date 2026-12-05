################################################################################
#
# libcgicc
#
################################################################################

LIBCGICC_VERSION = 3.2.20
LIBCGICC_SITE = $(BR2_GNU_MIRROR)/cgicc
LIBCGICC_SOURCE = cgicc-$(LIBCGICC_VERSION).tar.gz
LIBCGICC_LICENSE = LGPL-3.0+ (library), GFDL-1.2+ (docs)
LIBCGICC_LICENSE_FILES = COPYING.LIB COPYING.DOC
LIBCGICC_INSTALL_STAGING = YES
LIBCGICC_AUTORECONF = YES
LIBCGICC_CONFIG_SCRIPTS = cgicc-config
LIBCGICC_CONF_OPTS = \
	--disable-demos \
	--disable-doc

# libcgicc uses std::unary_function, which C++17 removed.
ifeq ($(BR2_TOOLCHAIN_USES_CLANG),y)
LIBCGICC_CONF_ENV += CXXFLAGS="$(TARGET_CXXFLAGS) -D_LIBCPP_ENABLE_CXX17_REMOVED_UNARY_BINARY_FUNCTION"
endif

define LIBCGICC_NO_LIBSTDCXX
	$(SED) 's/^libcgicc_la_LDFLAGS = -lstdc++ /libcgicc_la_LDFLAGS =/' $(@D)/cgicc/Makefile.am
endef
ifeq ($(BR2_TOOLCHAIN_USES_CLANG),y)
LIBCGICC_POST_PATCH_HOOKS += LIBCGICC_NO_LIBSTDCXX
endif

$(eval $(autotools-package))
