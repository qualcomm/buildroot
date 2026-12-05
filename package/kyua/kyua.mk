################################################################################
#
# kyua
#
################################################################################

KYUA_VERSION = 0.13
KYUA_SITE = https://github.com/jmmv/kyua/releases/download/kyua-$(KYUA_VERSION)
KYUA_DEPENDENCIES = host-pkgconf atf lutok sqlite
KYUA_CONF_OPTS = --without-doxygen --without-atf
KYUA_LICENSE = BSD-3-Clause
KYUA_LICENSE_FILES = LICENSE
KYUA_CONF_ENV = \
	kyua_cv_attribute_noreturn=yes \
	kyua_cv_getcwd_dyn=yes \
	kyua_cv_lchmod_works=no \
	kyua_cv_getopt_gnu=yes \
	kyua_cv_getopt_optind_reset_value=0 \
	kyua_cv_signals_lastno=15

define KYUA_INSTALL_CONFIG
	$(INSTALL) -D -m 644 $(@D)/examples/kyua.conf $(TARGET_DIR)/etc/kyua/kyua.conf
endef

KYUA_POST_INSTALL_HOOKS += KYUA_INSTALL_CONFIG

# kyua uses std::auto_ptr.
ifeq ($(BR2_TOOLCHAIN_USES_CLANG),y)
KYUA_CONF_ENV += CXXFLAGS="$(TARGET_CXXFLAGS) -D_LIBCPP_ENABLE_CXX17_REMOVED_AUTO_PTR -include iterator"
endif

$(eval $(autotools-package))
