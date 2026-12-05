################################################################################
#
# signal-estimator
#
################################################################################

SIGNAL_ESTIMATOR_VERSION = v0.0.4
SIGNAL_ESTIMATOR_SITE = https://github.com/gavv/signal-estimator
SIGNAL_ESTIMATOR_SITE_METHOD = git
SIGNAL_ESTIMATOR_GIT_SUBMODULES = YES

SIGNAL_ESTIMATOR_LICENSE = MIT
SIGNAL_ESTIMATOR_LICENSE_FILES = LICENSE

SIGNAL_ESTIMATOR_DEPENDENCIES = alsa-lib

SIGNAL_ESTIMATOR_CONF_OPTS += -DBUILD_GUI=OFF

# Missing #include <algorithm> in the bundled cxxopts.
ifeq ($(BR2_TOOLCHAIN_USES_CLANG),y)
SIGNAL_ESTIMATOR_CONF_OPTS += -DCMAKE_CXX_FLAGS="$(TARGET_CXXFLAGS) -include algorithm"
endif

$(eval $(cmake-package))
