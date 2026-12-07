################################################################################
#
# picotool
#
################################################################################

PICOTOOL_VERSION = 2.3.1
PICOTOOL_SITE = $(call github,raspberrypi,picotool,$(PICOTOOL_VERSION))
PICOTOOL_LICENSE = BSD-3-Clause
PICOTOOL_LICENSE_FILES = LICENSE.TXT

PICOTOOL_CONF_OPTS = -DPICO_SDK_PATH=$(STAGING_DIR)/usr/share/pico-sdk
PICOTOOL_DEPENDENCIES = libusb pico-sdk

HOST_PICOTOOL_CONF_OPTS = -DPICO_SDK_PATH=$(HOST_DIR)/share/pico-sdk
HOST_PICOTOOL_DEPENDENCIES = host-libusb host-pico-sdk

# Missing #include <iterator> and <ctime>, which libc++ does not pull in
# transitively.
ifeq ($(BR2_TOOLCHAIN_USES_CLANG),y)
PICOTOOL_CONF_OPTS += -DCMAKE_CXX_FLAGS="$(TARGET_CXXFLAGS) -include iterator -include ctime"
endif

$(eval $(cmake-package))
$(eval $(host-cmake-package))
