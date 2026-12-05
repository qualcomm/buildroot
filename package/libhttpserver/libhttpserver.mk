################################################################################
#
# libhttpserver
#
################################################################################

LIBHTTPSERVER_VERSION = 2.0.1
LIBHTTPSERVER_SITE = $(call github,etr,libhttpserver,$(LIBHTTPSERVER_VERSION))
LIBHTTPSERVER_LICENSE = LGPL-2.1+
LIBHTTPSERVER_LICENSE_FILES = COPYING.LESSER
LIBHTTPSERVER_INSTALL_STAGING = YES
LIBHTTPSERVER_CONF_OPTS = \
	--disable-examples \
	--enable-same-directory-build
LIBHTTPSERVER_AUTORECONF = YES
LIBHTTPSERVER_DEPENDENCIES = libmicrohttpd

ifeq ($(BR2_PACKAGE_LIBMICROHTTPD_SSL),y)
LIBHTTPSERVER_DEPENDENCIES += gnutls
else
LIBHTTPSERVER_CONF_ENV += ac_cv_header_gnutls_gnutls_h=no
endif

# configure.ac hardcodes libstdc++.
ifeq ($(BR2_TOOLCHAIN_USES_CLANG),y)
define LIBHTTPSERVER_NO_LIBSTDCXX
	$(SED) '/^AM_LDFLAGS="-lstdc++"/d' $(@D)/configure.ac
endef
LIBHTTPSERVER_POST_PATCH_HOOKS += LIBHTTPSERVER_NO_LIBSTDCXX
endif

$(eval $(autotools-package))
