################################################################################
#
# python-remi
#
################################################################################

PYTHON_REMI_VERSION = 2022.7.27-37-g18505f6439849c6e01695dd90dbf680d5ffb0a14
PYTHON_REMI_SITE = $(call github,rawpython,remi,$(PYTHON_REMI_VERSION))

PYTHON_REMI_LICENSE = Apache-2.0
PYTHON_REMI_LICENSE_FILES = LICENSE
PYTHON_REMI_SETUP_TYPE = setuptools

PYTHON_REMI_DEPENDENCIES += host-python-setuptools-scm

# Outside git, setup.py sets use_scm_version to False, which setuptools_scm
# rejects.
define PYTHON_REMI_FIX_SCM_VERSION
	$(SED) "s/params\['use_scm_version'\] = False/del params['use_scm_version']/" $(@D)/setup.py
endef
PYTHON_REMI_POST_PATCH_HOOKS += PYTHON_REMI_FIX_SCM_VERSION

$(eval $(python-package))
