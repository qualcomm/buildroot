################################################################################
#
# docopt-cpp
#
################################################################################

DOCOPT_CPP_VERSION = 0.6.3
DOCOPT_CPP_SITE = $(call github,docopt,docopt.cpp,v$(DOCOPT_CPP_VERSION))
DOCOPT_CPP_INSTALL_STAGING = YES
DOCOPT_CPP_LICENSE = BSL-1.0 or MIT
DOCOPT_CPP_LICENSE_FILES = LICENSE-Boost-1.0 LICENSE-MIT

# Missing #include <algorithm>, which libc++ does not pull in transitively.
ifeq ($(BR2_TOOLCHAIN_USES_CLANG),y)
DOCOPT_CPP_CONF_OPTS += -DCMAKE_CXX_FLAGS="$(TARGET_CXXFLAGS) -include algorithm"
endif

$(eval $(cmake-package))
