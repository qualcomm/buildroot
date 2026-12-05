################################################################################
#
# python-autobahn
#
################################################################################

PYTHON_AUTOBAHN_VERSION = 26.11.1
PYTHON_AUTOBAHN_SOURCE = autobahn-$(PYTHON_AUTOBAHN_VERSION).tar.gz
PYTHON_AUTOBAHN_SITE = https://files.pythonhosted.org/packages/08/15/694ed91f8f28d8c74b424a8a80208d4f221c12ae5d2fbee4d5041cdf1d0d
PYTHON_AUTOBAHN_LICENSE = MIT
PYTHON_AUTOBAHN_LICENSE_FILES = LICENSE
PYTHON_AUTOBAHN_CPE_ID_VENDOR = crossbar
PYTHON_AUTOBAHN_CPE_ID_PRODUCT = autobahn
PYTHON_AUTOBAHN_SETUP_TYPE = hatch
PYTHON_AUTOBAHN_DEPENDENCIES = host-python-cffi host-python-setuptools

# The NVX extensions are built with -march=native, and the wheel carries its
# own flatc, which collides with the one from flatbuffers.
PYTHON_AUTOBAHN_ENV += AUTOBAHN_USE_NVX=0
define PYTHON_AUTOBAHN_REMOVE_CONFLICTING_FLATC
	rm -f $(TARGET_DIR)/usr/bin/flatc
endef
ifeq ($(BR2_PACKAGE_FLATBUFFERS),y)
PYTHON_AUTOBAHN_DEPENDENCIES += flatbuffers
PYTHON_AUTOBAHN_PRE_INSTALL_TARGET_HOOKS += PYTHON_AUTOBAHN_REMOVE_CONFLICTING_FLATC
endif

$(eval $(python-package))
