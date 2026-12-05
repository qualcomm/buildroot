################################################################################
#
# libebml
#
################################################################################

LIBEBML_VERSION = 1.4.5
LIBEBML_SOURCE = libebml-$(LIBEBML_VERSION).tar.xz
LIBEBML_SITE = http://dl.matroska.org/downloads/libebml
LIBEBML_INSTALL_STAGING = YES
LIBEBML_LICENSE = LGPL-2.1+
LIBEBML_LICENSE_FILES = LICENSE.LGPL
LIBEBML_CPE_ID_VENDOR = matroska

# Missing #include <iterator>, which libc++ does not pull in transitively.
ifeq ($(BR2_TOOLCHAIN_USES_CLANG),y)
LIBEBML_CONF_OPTS += -DCMAKE_CXX_FLAGS="$(TARGET_CXXFLAGS) -include iterator"
endif

$(eval $(cmake-package))
