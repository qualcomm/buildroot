################################################################################
#
# foot
#
################################################################################

FOOT_VERSION = 1.28.0
FOOT_SITE = https://codeberg.org/dnkl/foot.git
FOOT_SITE_METHOD = git
FOOT_LICENSE = MIT
FOOT_LICENSE_FILES = LICENSE
FOOT_DEPENDENCIES = \
	fcft \
	fontconfig \
	freetype \
	libxkbcommon \
	pixman \
	tllist \
	wayland \
	wayland-protocols

FOOT_CONF_OPTS = \
	-Ddocs=disabled \
	-Dtests=false

ifeq ($(BR2_PACKAGE_SYSTEMD),y)
FOOT_DEPENDENCIES += systemd
endif

# As recommended by upstream foot, prefer ncurses terminfo if
# available.
ifeq ($(BR2_PACKAGE_NCURSES),y)
FOOT_CONF_OPTS += -Dterminfo=disabled
endif

ifeq ($(BR2_PACKAGE_LIBUTEMPTER),y)
FOOT_DEPENDENCIES += libutempter
FOOT_CONF_OPTS += -Dutmp-backend='libutempter'
else
FOOT_CONF_OPTS += -Dutmp-backend='none'
endif

ifeq ($(BR2_PACKAGE_FOOT_GRAPHEME_CLUSTERING),y)
FOOT_DEPENDENCIES += utf8proc
FOOT_CONF_OPTS += -Dgrapheme-clustering=enabled
else
FOOT_CONF_OPTS += -Dgrapheme-clustering=disabled
endif

ifeq ($(BR2_PACKAGE_FOOT_THEMES),y)
FOOT_CONF_OPTS += -Dthemes=true
else
FOOT_CONF_OPTS += -Dthemes=false
endif

# New clang warning about __COUNTER__, promoted to an error.
ifeq ($(BR2_TOOLCHAIN_USES_CLANG),y)
FOOT_CFLAGS = $(TARGET_CFLAGS) -Wno-unknown-warning-option -Wno-c2y-extensions -Wno-unused-but-set-global
endif

$(eval $(meson-package))
