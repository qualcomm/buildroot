################################################################################
#
# liboping
#
################################################################################

LIBOPING_VERSION = 1.10.0
LIBOPING_SITE = http://noping.cc/files
LIBOPING_SOURCE = liboping-$(LIBOPING_VERSION).tar.bz2
LIBOPING_INSTALL_STAGING = YES
LIBOPING_CONF_OPTS = --without-perl-bindings
LIBOPING_LICENSE = LGPL-2.1+, GPL-2.0
LIBOPING_LICENSE_FILES = COPYING
LIBOPING_CPE_ID_VENDOR = noping

ifeq ($(BR2_PACKAGE_NCURSES),y)
LIBOPING_DEPENDENCIES += ncurses
LIBOPING_CONF_OPTS += --with-ncurses
else
LIBOPING_CONF_OPTS += --without-ncurses
endif

# New clang warning, promoted to an error by -Werror.
ifeq ($(BR2_TOOLCHAIN_USES_CLANG),y)
LIBOPING_CONF_ENV += CFLAGS="$(TARGET_CFLAGS) -Wno-unknown-warning-option -Wno-unused-but-set-global"
endif

$(eval $(autotools-package))
