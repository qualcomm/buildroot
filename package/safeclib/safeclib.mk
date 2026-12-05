################################################################################
#
# safeclib
#
################################################################################

SAFECLIB_VERSION = 3.9.1
SAFECLIB_SITE = \
	https://github.com/rurban/safeclib/releases/download/v$(SAFECLIB_VERSION)
SAFECLIB_SOURCE = safeclib-$(SAFECLIB_VERSION).tar.xz
SAFECLIB_LICENSE = MIT
SAFECLIB_LICENSE_FILES = COPYING
SAFECLIB_INSTALL_STAGING = YES
SAFECLIB_CONF_ENV = CFLAGS="$(TARGET_CFLAGS) -std=c99"
# -fstack-protector-strong is used by default. Disable that so the
# BR2_SSP_* options in the toolchain wrapper are used instead
SAFECLIB_CONF_OPTS = --disable-hardening

# configure accepts -mretpoline, which clang then reports as unused under -Werror.
ifeq ($(BR2_TOOLCHAIN_USES_CLANG),y)
SAFECLIB_CONF_ENV = CFLAGS="$(TARGET_CFLAGS) -std=c99 -Wno-unused-command-line-argument"
endif

$(eval $(autotools-package))
