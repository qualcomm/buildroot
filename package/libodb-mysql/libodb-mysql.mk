################################################################################
#
# libodb-mysql
#
################################################################################

LIBODB_MYSQL_VERSION_MAJOR = 2.4
LIBODB_MYSQL_VERSION = $(LIBODB_MYSQL_VERSION_MAJOR).0
LIBODB_MYSQL_SOURCE = libodb-mysql-$(LIBODB_MYSQL_VERSION).tar.bz2
LIBODB_MYSQL_SITE = https://www.codesynthesis.com/download/odb/$(LIBODB_MYSQL_VERSION_MAJOR)
LIBODB_MYSQL_INSTALL_STAGING = YES
LIBODB_MYSQL_LICENSE = GPL-2.0
LIBODB_MYSQL_LICENSE_FILES = LICENSE
LIBODB_MYSQL_DEPENDENCIES = libodb mariadb
LIBODB_MYSQL_CONF_ENV = \
	CXXFLAGS="$(TARGET_CXXFLAGS) -std=c++11" \
	LIBS=`$(STAGING_DIR)/usr/bin/mysql_config --libs`

# The package's top-level "version" file shadows the C++ <version> header.
ifeq ($(BR2_TOOLCHAIN_USES_CLANG),y)
define LIBODB_MYSQL_RENAME_VERSION_FILE
	mv $(@D)/version $(@D)/version.txt
	$(SED) '/^dist_doc_DATA/s/ version$$/ version.txt/' $(@D)/Makefile
endef
LIBODB_MYSQL_POST_CONFIGURE_HOOKS += LIBODB_MYSQL_RENAME_VERSION_FILE
endif

$(eval $(autotools-package))
