################################################################################
#
# tinyalsa
#
################################################################################

TINYALSA_VERSION = 2.0.0
TINYALSA_SITE = $(call github,tinyalsa,tinyalsa,v$(TINYALSA_VERSION))
TINYALSA_LICENSE = BSD-3-Clause
TINYALSA_LICENSE_FILES = NOTICE
TINYALSA_INSTALL_STAGING = YES
TINYALSA_CONF_OPTS = -Ddocs=disabled -Dexamples=disabled

ifeq ($(BR2_PACKAGE_TINYALSA_TOOLS),y)
TINYALSA_CONF_OPTS += -Dutils=enabled
else
TINYALSA_CONF_OPTS += -Dutils=disabled
endif

# meson.build does not install attributes.h, which pcm.h includes.
define TINYALSA_INSTALL_ATTRIBUTES_H
	$(INSTALL) -D -m 0644 $(@D)/include/tinyalsa/attributes.h \
		$(STAGING_DIR)/usr/include/tinyalsa/attributes.h
endef
TINYALSA_POST_INSTALL_STAGING_HOOKS += TINYALSA_INSTALL_ATTRIBUTES_H

$(eval $(meson-package))
