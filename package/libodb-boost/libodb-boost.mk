################################################################################
#
# libodb-boost
#
################################################################################

LIBODB_BOOST_VERSION_MAJOR = 2.4
LIBODB_BOOST_VERSION = $(LIBODB_BOOST_VERSION_MAJOR).0
LIBODB_BOOST_SOURCE = libodb-boost-$(LIBODB_BOOST_VERSION).tar.bz2
LIBODB_BOOST_SITE = https://www.codesynthesis.com/download/odb/$(LIBODB_BOOST_VERSION_MAJOR)
LIBODB_BOOST_INSTALL_STAGING = YES
LIBODB_BOOST_LICENSE = GPL-2.0
LIBODB_BOOST_LICENSE_FILES = LICENSE
LIBODB_BOOST_DEPENDENCIES = boost libodb
HOST_LIBODB_BOOST_DEPENDENCIES = host-boost host-libodb
LIBODB_BOOST_CONF_ENV = CXXFLAGS="$(TARGET_CXXFLAGS) -std=c++11"
HOST_LIBODB_BOOST_CONF_ENV = CXXFLAGS="$(HOST_CXXFLAGS) -std=c++11"

# The package's top-level "version" file shadows the C++ <version> header.
ifeq ($(BR2_TOOLCHAIN_USES_CLANG),y)
define LIBODB_BOOST_RENAME_VERSION_FILE
	mv $(@D)/version $(@D)/version.txt
	$(SED) '/^dist_doc_DATA/s/ version$$/ version.txt/' $(@D)/Makefile
endef
LIBODB_BOOST_POST_CONFIGURE_HOOKS += LIBODB_BOOST_RENAME_VERSION_FILE
endif

$(eval $(autotools-package))
$(eval $(host-autotools-package))
