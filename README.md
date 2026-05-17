# Android Phone Mirror

Android Phone Mirror is a small macOS app that opens a scrcpy mirror for a
USB-connected Android device authorized through adb.

## Requirements

Install dependencies:

```bash
brew install android-platform-tools scrcpy
```

On the Android device:

1. Enable Developer Options.
2. Enable USB debugging.
3. Connect the phone by USB.
4. Allow the USB debugging prompt on the phone.

## Usage

Double-click `Android Phone Mirror.app`.

If no authorized device is found, the app shows a macOS alert.

Version 1.2.0 behavior:

- If multiple Android devices are connected, the app asks which device to mirror.
- Normal double-click starts mirroring immediately.
- If `adb` or `scrcpy` is missing, the app shows a diagnostic dialog and can copy the Homebrew install command to the clipboard.
- If the phone is missing or unauthorized, the app shows setup steps for USB debugging.

## Privacy

The app runs locally. It does not upload the phone screen and does not
automatically save screenshots or recordings.

See `PRIVACY.md` for details.
