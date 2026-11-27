-- KOReader plugin (koreader/plugins/ on the device), written 2026-11-27 for v2026.07.1. A plugin, not a user patch:
-- the F-Droid build of KOReader (org.koreader.launcher.fdroid) never runs user patches (frontend/userpatch.lua
-- returns early on that flavor, since koreader#9104), but it loads plugins from the data folder.
--
-- Makes KOReader on Android follow the device's orientation, like other apps. KOReader's manifest asks for
-- screenOrientation="nosensor" and every rotation KOReader sets locks one orientation, so the accelerometer is ignored
-- (upstream issue koreader#13038; the fix, PR koreader#15507 with android-luajit-launcher#594, is open and stalled).
-- This plugin asks Android for SCREEN_ORIENTATION_FULL_USER: the app turns with the device unless the system rotation
-- lock (quick settings) is on, and then it stays as locked. The resize that follows goes through KOReader's own
-- APP_CMD_CONFIG_CHANGED handler, the path of split-screen resizes and of its manual rotation on Android.
-- KOReader's own rotation requests (each book's saved rotation, the file manager's default rotation, the Rotation menu,
-- the bottom-menu rotation icons) become the same request, so they no longer lock the orientation: to keep one, use
-- the system rotation lock. Disable the plugin (Tools > More tools > Plugin management) to get KOReader's behaviour
-- back at the next start.
local Device = require("device")
local WidgetContainer = require("ui/widget/container/widgetcontainer")

local FollowRotation = WidgetContainer:extend{ name = "followrotation" }

if not Device:isAndroid() then return FollowRotation end
local android = require("android")
if not android.hasNativeRotation() then return FollowRotation end -- Chromebooks: Android does not rotate the window
local ffi = require("ffi")

-- android.content.pm.ActivityInfo.SCREEN_ORIENTATION_FULL_USER. android.orientation.set refuses values above
-- FULL_SENSOR (10), so MainActivity.setScreenOrientation is called directly; it passes the values it does not remap
-- (it only swaps the four fixed orientations) straight to requestedOrientation.
local FULL_USER = 13

local function follow_device()
    android.jni:context(android.app.activity.vm, function(jni)
        jni:callVoidMethod(android.app.activity.clazz, "setScreenOrientation", "(I)V", ffi.new("int32_t", FULL_USER))
    end)
end

Device.screen.setRotationMode = follow_device
require("apps/reader/modules/readerview").onSetRotationMode = follow_device
require("apps/filemanager/filemanager").onSetRotationMode = follow_device
follow_device()

return FollowRotation
