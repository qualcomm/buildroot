################################################################################
#
# libnetfilter_acct
#
################################################################################

LIBNETFILTER_ACCT_VERSION = 1.0.3
LIBNETFILTER_ACCT_SOURCE = libnetfilter_acct-$(LIBNETFILTER_ACCT_VERSION).tar.bz2
LIBNETFILTER_ACCT_SITE = https://www.netfilter.org/projects/libnetfilter_acct/files
LIBNETFILTER_ACCT_INSTALL_STAGING = YES
LIBNETFILTER_ACCT_DEPENDENCIES = host-pkgconf libmnl
LIBNETFILTER_ACCT_LICENSE = LGPL-2.1+
LIBNETFILTER_ACCT_LICENSE_FILES = COPYING

# clang ignores the visibility attribute EXPORT_SYMBOL() adds after each
# definition, which would leave the library exporting nothing.
ifeq ($(BR2_TOOLCHAIN_USES_CLANG),y)
LIBNETFILTER_ACCT_CONF_ENV += CFLAGS="$(TARGET_CFLAGS) -fvisibility=default"
endif

$(eval $(autotools-package))
