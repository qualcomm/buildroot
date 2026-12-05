################################################################################
#
# lua-ev
#
################################################################################

LUA_EV_VERSION = 1.5
LUA_EV_SITE = $(call github,brimworks,lua-ev,v$(LUA_EV_VERSION))
LUA_EV_DEPENDENCIES = luainterpreter libev
LUA_EV_LICENSE = MIT
LUA_EV_LICENSE_FILES = README
LUA_EV_CONF_OPTS = -DINSTALL_CMOD="/usr/lib/lua/$(LUAINTERPRETER_ABIVER)"

# CMake 4 rejects the package's cmake_minimum_required.
LUA_EV_CONF_OPTS += -DCMAKE_POLICY_VERSION_MINIMUM=3.5

$(eval $(cmake-package))
