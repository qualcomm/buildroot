################################################################################
#
# librsvg
#
################################################################################

LIBRSVG_VERSION_MAJOR = 2.50
LIBRSVG_VERSION = $(LIBRSVG_VERSION_MAJOR).9
LIBRSVG_SITE = https://download.gnome.org/sources/librsvg/$(LIBRSVG_VERSION_MAJOR)
LIBRSVG_SOURCE = librsvg-$(LIBRSVG_VERSION).tar.xz
LIBRSVG_INSTALL_STAGING = YES
LIBRSVG_CONF_ENV = \
	LIBS=$(TARGET_NLS_LIBS) \
	RUST_TARGET=$(RUSTC_TARGET_NAME)
LIBRSVG_CONF_OPTS = --disable-pixbuf-loader --disable-tools
HOST_LIBRSVG_CONF_OPTS = --enable-introspection=no
LIBRSVG_DEPENDENCIES = cairo host-gdk-pixbuf gdk-pixbuf host-rustc libglib2 libxml2 pango \
	$(TARGET_NLS_DEPENDENCIES)
HOST_LIBRSVG_DEPENDENCIES = host-cairo host-gdk-pixbuf host-libglib2 host-libxml2 host-pango host-rustc
LIBRSVG_LICENSE = LGPL-2.1+
LIBRSVG_LICENSE_FILES = COPYING.LIB
LIBRSVG_CPE_ID_VENDOR = gnome
# We're patching gdk-pixbuf-loader/Makefile.am
LIBRSVG_AUTORECONF = YES

ifeq ($(BR2_PACKAGE_GOBJECT_INTROSPECTION),y)
LIBRSVG_CONF_OPTS += --enable-introspection
LIBRSVG_DEPENDENCIES += gobject-introspection
else
LIBRSVG_CONF_OPTS += --disable-introspection
endif

# Rust on Hexagon needs libunwind, and the old vendored getrandom asks musl for
# open64, which no longer exists.
ifeq ($(BR2_hexagon),y)
LIBRSVG_CONF_ENV += LIBS="$(TARGET_NLS_LIBS) -lunwind"
define LIBRSVG_GETRANDOM_NO_OPEN64
	for d in $(@D)/vendor/getrandom $(@D)/vendor/getrandom-0.1.16; do \
		$(SED) 's/use libc::open64 as open;/use libc::open;/' $$d/src/util_libc.rs && \
		$(SED) 's/"files":{[^}]*}/"files":{}/' $$d/.cargo-checksum.json || exit 1; \
	done
endef
LIBRSVG_POST_PATCH_HOOKS += LIBRSVG_GETRANDOM_NO_OPEN64
endif

$(eval $(autotools-package))
$(eval $(host-autotools-package))
