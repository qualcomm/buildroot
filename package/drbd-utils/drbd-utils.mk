################################################################################
#
# drbd-utils
#
################################################################################

DRBD_UTILS_VERSION = 9.34.0
DRBD_UTILS_SITE = http://pkg.linbit.com/downloads/drbd/utils
DRBD_UTILS_LICENSE = GPL-2.0+
DRBD_UTILS_LICENSE_FILES = COPYING
DRBD_UTILS_SELINUX_MODULES = drbd
DRBD_UTILS_DEPENDENCIES = host-flex

DRBD_UTILS_CONF_OPTS = --with-distro=generic --without-manual

ifeq ($(BR2_INIT_SYSTEMD),y)
DRBD_UTILS_CONF_OPTS += --with-initscripttype=systemd
DRBD_UTILS_DEPENDENCIES += systemd
else
DRBD_UTILS_CONF_OPTS += --with-initscripttype=sysv
endif

ifeq ($(BR2_TOOLCHAIN_HAS_THREADS)$(BR2_TOOLCHAIN_HAS_SYNC_1),yy)
DRBD_UTILS_CONF_OPTS += --with-drbdmon
else
DRBD_UTILS_CONF_OPTS += --without-drbdmon
endif

ifeq ($(BR2_PACKAGE_HAS_UDEV),y)
DRBD_UTILS_CONF_OPTS += --with-udev=yes
DRBD_UTILS_DEPENDENCIES += udev
else
DRBD_UTILS_CONF_OPTS += --with-udev=no
endif

# New clang warning, promoted to an error by -Werror.
ifeq ($(BR2_TOOLCHAIN_USES_CLANG),y)
DRBD_UTILS_CONF_ENV += CXXFLAGS="$(TARGET_CXXFLAGS) -Wno-unknown-warning-option -Wno-defaulted-function-deleted"
endif

# drbdmon hardcodes -Werror, which new clang warnings trip.
ifeq ($(BR2_TOOLCHAIN_USES_CLANG),y)
define DRBD_UTILS_NO_WERROR
	$(SED) 's/ -Werror -pedantic-errors / -include time.h -include sched.h -include stdlib.h -include errno.h -include exception /' $(@D)/user/drbdmon/Makefile.in
endef
DRBD_UTILS_POST_PATCH_HOOKS += DRBD_UTILS_NO_WERROR
endif

$(eval $(autotools-package))
