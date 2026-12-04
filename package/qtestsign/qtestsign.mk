################################################################################
#
# qtestsign
#
################################################################################

# There are no releases or tags
QTESTSIGN_VERSION = 0eef3b552b1ada848f22bad38ab2e40407307c5b
QTESTSIGN_SITE = $(call github,msm8916-mainline,qtestsign,$(QTESTSIGN_VERSION))
QTESTSIGN_LICENSE = GPL-2.0-only
QTESTSIGN_LICENSE_FILES = COPYING
QTESTSIGN_SETUP_TYPE = pep517
HOST_QTESTSIGN_DEPENDENCIES = \
	host-python-cryptography \
	host-python-setuptools

$(eval $(host-python-package))
