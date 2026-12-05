################################################################################
#
# lcdapi
#
################################################################################

LCDAPI_VERSION = 0.11
LCDAPI_SITE = $(call github,spdawson,lcdapi,v$(LCDAPI_VERSION))
LCDAPI_LICENSE = LGPL-2.1+
LCDAPI_LICENSE_FILES = COPYING
LCDAPI_AUTORECONF = YES
LCDAPI_INSTALL_STAGING = YES

# -Werror trips over a clang warning about "using namespace std".
ifeq ($(BR2_TOOLCHAIN_USES_CLANG),y)
LCDAPI_CONF_ENV += CXXFLAGS="$(TARGET_CXXFLAGS) -Wno-error"
endif

$(eval $(autotools-package))
