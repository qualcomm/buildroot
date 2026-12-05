################################################################################
#
# uboot-bootcount
#
################################################################################

UBOOT_BOOTCOUNT_VERSION = 3.2.0
UBOOT_BOOTCOUNT_SITE = $(call github,VoltServer,uboot-bootcount,v$(UBOOT_BOOTCOUNT_VERSION))
UBOOT_BOOTCOUNT_LICENSE = GPL-3.0
UBOOT_BOOTCOUNT_LICENSE_FILES = COPYING

# sources fetched from github, no configure script
UBOOT_BOOTCOUNT_AUTORECONF = YES

# New clang warning, promoted to an error by -Werror.
ifeq ($(BR2_TOOLCHAIN_USES_CLANG),y)
UBOOT_BOOTCOUNT_CONF_ENV += CFLAGS="$(TARGET_CFLAGS) -Wno-strict-prototypes"
endif

$(eval $(autotools-package))
