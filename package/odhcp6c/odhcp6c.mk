################################################################################
#
# odhcp6c
#
################################################################################

ODHCP6C_VERSION = 10a52220aec9d45803518d8cc4d63e552484ed61
ODHCP6C_SITE = https://git.openwrt.org/project/odhcp6c.git
ODHCP6C_SITE_METHOD = git
ODHCP6C_LICENSE = GPL-2.0
ODHCP6C_LICENSE_FILES = COPYING
ODHCP6C_DEPENDENCIES = libubox

define ODHCP6C_INSTALL_SCRIPT
	$(INSTALL) -m 0755 -D $(@D)/odhcp6c-example-script.sh \
		$(TARGET_DIR)/usr/sbin/odhcp6c-update
endef

ODHCP6C_POST_INSTALL_TARGET_HOOKS += ODHCP6C_INSTALL_SCRIPT

# The build passes gcc-only warning options alongside -Werror.
ifeq ($(BR2_TOOLCHAIN_USES_CLANG),y)
ODHCP6C_CONF_OPTS += -DCMAKE_C_FLAGS="$(TARGET_CFLAGS) -Wno-unknown-warning-option"
endif

define ODHCP6C_NO_WERROR
	$(SED) '/ PRIVATE -Werror)$$/d' $(@D)/CMakeLists.txt
	$(SED) '/ PRIVATE -Werror=format-nonliteral)$$/d' $(@D)/CMakeLists.txt
endef
ifeq ($(BR2_TOOLCHAIN_USES_CLANG),y)
ODHCP6C_POST_PATCH_HOOKS += ODHCP6C_NO_WERROR
endif

$(eval $(cmake-package))
