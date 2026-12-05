################################################################################
#
# edid-decode
#
################################################################################

EDID_DECODE_VERSION = 6f117a8f8c0e76e85f599a8b05c21c5f51c5c3c1
EDID_DECODE_SITE = https://git.linuxtv.org/edid-decode.git
EDID_DECODE_SITE_METHOD = git
EDID_DECODE_LICENSE = MIT
EDID_DECODE_LICENSE_FILES = LICENSE

# Missing #include <cstdlib>, which libc++ does not pull in transitively.
ifeq ($(BR2_TOOLCHAIN_USES_CLANG),y)
EDID_DECODE_CXXFLAGS = $(TARGET_CXXFLAGS) -include cstdlib
endif

$(eval $(meson-package))
