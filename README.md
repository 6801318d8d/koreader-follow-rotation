# Follow device rotation: a KOReader plugin for Android

KOReader on Android ignores the accelerometer: it stays in the rotation set in Settings → Screen → Rotation, whatever
the device's auto-rotate setting ([koreader#13038](https://github.com/koreader/koreader/issues/13038)). This plugin
makes KOReader turn with the device like other apps, until native support
([koreader#15507](https://github.com/koreader/koreader/pull/15507)) is merged.

## What it does

- KOReader follows the device's orientation, unless the system rotation lock (quick settings) is on: then it keeps
  the locked orientation, like other apps.
- KOReader's own rotation requests (each book's saved rotation, the file manager's default rotation, the Rotation menu
  and the bottom-menu rotation icons) no longer lock the orientation. To keep one orientation, use the system rotation
  lock.
- No rebuild needed. Being a plugin, it also works on the F-Droid build, which does not run user patches.

## Install

1. Download this repository (Code → Download ZIP) and copy the folder `followrotation.koplugin` into
   `koreader/plugins/` on the device's internal storage, next to the other `.koplugin` folders.
2. Restart KOReader.

To undo it: Tools → More tools → Plugin management → untick "Follow device rotation" and restart KOReader, or delete
the folder.

## How it works

KOReader's Android manifest declares `screenOrientation="nosensor"`, and `Screen:setRotationMode` locks one of the
four orientations through `MainActivity.setScreenOrientation`. The plugin calls the same Java method with
`SCREEN_ORIENTATION_FULL_USER` (13). The launcher passes values it does not remap straight to `requestedOrientation`;
`android.orientation.set` cannot be used, as it refuses values above `FULL_SENSOR`. When Android rotates the window,
KOReader's own `APP_CMD_CONFIG_CHANGED` handler resizes the screen and lays out the file manager or the book again:
the same path as a split-screen resize or a manual rotation on Android. The plugin replaces `Screen:setRotationMode`,
`ReaderView:onSetRotationMode` and `FileManager:onSetRotationMode` with the same request.

## Tested

KOReader v2026.07.1 (F-Droid build) on an Android 16 tablet: turns to 90°, 180° and 270° and back, with the file
manager and with an EPUB, and taps after each turn.

## Limits

- KOReader's Rotation menu no longer changes the rotation: use the system rotation lock instead.
- The check mark in the Rotation menu may not match the screen: the launcher works out the device's natural
  orientation from the window's shape when KOReader starts.
- On devices where Android does not rotate the window (Chromebooks) and outside Android, the plugin does nothing.

## Licence

AGPL-3.0, like KOReader.
