################################################################################
#
# cannelloni
#
################################################################################

CANNELLONI_VERSION = 2.1.2
CANNELLONI_SITE = $(call github,mguentner,cannelloni,v$(CANNELLONI_VERSION))
CANNELLONI_LICENSE = GPL-2.0
CANNELLONI_LICENSE_FILES = gpl-2.0.txt
CANNELLONI_CONF_OPTS = -DCMAKE_CXX_FLAGS="-std=c++11"

ifeq ($(BR2_PACKAGE_LKSCTP_TOOLS),y)
CANNELLONI_CONF_OPTS += -DSCTP_SUPPORT=ON
CANNELLONI_DEPENDENCIES += lksctp-tools
else
CANNELLONI_CONF_OPTS += -DSCTP_SUPPORT=OFF
endif

# -Werror trips over clang's variable-length-array extension warning.
ifeq ($(BR2_TOOLCHAIN_USES_CLANG),y)
CANNELLONI_CONF_OPTS += -DCMAKE_CXX_FLAGS="$(TARGET_CXXFLAGS) -std=c++11 -Wno-unknown-warning-option -Wno-vla-cxx-extension"
endif

# -Werror trips over clang's variable-length-array extension warning.
ifeq ($(BR2_TOOLCHAIN_USES_CLANG),y)
define CANNELLONI_NO_WERROR
	$(SED) 's/ -Werror")/")/' $(@D)/CMakeLists.txt
endef
CANNELLONI_POST_PATCH_HOOKS += CANNELLONI_NO_WERROR
endif

$(eval $(cmake-package))
