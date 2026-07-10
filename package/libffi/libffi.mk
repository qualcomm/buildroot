################################################################################
#
# libffi
#
################################################################################

LIBFFI_VERSION = 3.8.0
LIBFFI_SITE = \
	https://github.com/libffi/libffi/releases/download/v$(LIBFFI_VERSION)
LIBFFI_LICENSE = MIT
LIBFFI_LICENSE_FILES = LICENSE
LIBFFI_CPE_ID_VALID = YES
LIBFFI_INSTALL_STAGING = YES
# We're patching configure.ac
LIBFFI_AUTORECONF = YES
LIBFFI_CONF_OPTS = --disable-multi-os-directory

# The static exec trampolines is enabled by default since
# libffi 3.4.2. However it doesn't work with gobject-introspection.
LIBFFI_CONF_OPTS += --disable-exec-static-tramp

ifeq ($(BR2_hexagon),y)
# Both hexagon-unknown-linux-musl-ld.lld and -ld.eld silently drop every
# symbol from a version-script node other than the first (e.g. all of
# LIBFFI_CLOSURE_8.0 goes missing from .dynsym, though the symbols are
# still present in the .so and in the version *definition* section) --
# a linker limitation on this still-immature target, not an ABI issue.
# Disable symbol versioning so plain unversioned exports are used instead.
LIBFFI_CONF_OPTS += --disable-symvers
endif

$(eval $(autotools-package))
$(eval $(host-autotools-package))
