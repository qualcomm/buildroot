################################################################################
#
# pdbg
#
################################################################################

PDBG_VERSION = 3.5
PDBG_SITE = $(call github,open-power,pdbg,v$(PDBG_VERSION))
PDBG_LICENSE = Apache-2.0
PDBG_LICENSE_FILES = COPYING
PDBG_AUTORECONF = YES
PDBG_DEPENDENCIES = host-dtc

PDBG_MAKE_OPTS = "GIT_SHA1=\"v$(PDBG_VERSION)\""

# New clang warning, promoted to an error by -Werror.
ifeq ($(BR2_TOOLCHAIN_USES_CLANG),y)
PDBG_CONF_ENV += CFLAGS="$(TARGET_CFLAGS) -Wno-error"
endif

$(eval $(autotools-package))
