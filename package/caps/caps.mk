################################################################################
#
# caps
#
################################################################################

CAPS_VERSION = 0.9.26
CAPS_SOURCE = caps_$(CAPS_VERSION).tar.bz2
CAPS_SITE = http://quitte.de/dsp
CAPS_LICENSE = GPL-3.0+
CAPS_LICENSE_FILES = COPYING

# Need to pass TARGET_CONFIGURE_OPTS in the environment to not
# override the LDFLAGS definition of the Makefile.
CAPS_MAKE_ENV = \
	$(TARGET_MAKE_ENV) \
	$(TARGET_CONFIGURE_OPTS) \
	CFLAGS="$(TARGET_CXXFLAGS)"

# caps Makefile uses CC and CFLAGS, but for C++
CAPS_MAKE_OPTS = \
	CC="$(TARGET_CXX)" \
	STRIP=/bin/true

define CAPS_BUILD_CMDS
	$(CAPS_MAKE_ENV) $(MAKE) $(CAPS_MAKE_OPTS) all -C $(@D)
endef

define CAPS_INSTALL_TARGET_CMDS
	$(CAPS_MAKE_ENV) $(MAKE) $(CAPS_MAKE_OPTS) \
		DESTDIR=$(TARGET_DIR) install -C $(@D)
endef

# The sources use "register", which C++17 removed.
ifeq ($(BR2_TOOLCHAIN_USES_CLANG),y)
CAPS_MAKE_ENV += CFLAGS="$(TARGET_CXXFLAGS) -Wno-register"
endif

# clang cannot pass a builtin function as a template argument.
ifeq ($(BR2_TOOLCHAIN_USES_CLANG),y)
define CAPS_NO_BUILTIN_TEMPLATE_ARGS
	$(SED) 's/v4f_map<__builtin_/v4f_map<::/g' $(@D)/dsp/*.h
endef
CAPS_POST_PATCH_HOOKS += CAPS_NO_BUILTIN_TEMPLATE_ARGS
endif

$(eval $(generic-package))
