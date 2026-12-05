################################################################################
#
# ibm-sw-tpm2
#
################################################################################

IBM_SW_TPM2_VERSION = rev183-2026-08-26
IBM_SW_TPM2_SITE = https://git.code.sf.net/p/ibmswtpm2/tpm2
IBM_SW_TPM2_SITE_METHOD = git
IBM_SW_TPM2_LICENSE = BSD-3-Clause
IBM_SW_TPM2_LICENSE_FILES = LICENSE
IBM_SW_TPM2_DEPENDENCIES = openssl

# New clang warning, promoted to an error by -Werror.
ifeq ($(BR2_TOOLCHAIN_USES_CLANG),y)
define IBM_SW_TPM2_NO_WERROR
	$(SED) 's/-Werror -Wsign-compare/-Wsign-compare/' $(@D)/src/makefile
endef
IBM_SW_TPM2_POST_PATCH_HOOKS += IBM_SW_TPM2_NO_WERROR
endif

define IBM_SW_TPM2_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D)/src $(TARGET_CONFIGURE_OPTS)
endef

define IBM_SW_TPM2_INSTALL_TARGET_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D)/src $(TARGET_CONFIGURE_OPTS) install \
		DESTDIR=$(TARGET_DIR)
endef

$(eval $(generic-package))
