# Privacy Policy

Android Phone Mirror is a local macOS utility for mirroring a USB-connected
Android device using adb and scrcpy.

## Data Collection

Android Phone Mirror does not collect analytics, does not contact a backend
service, and does not upload phone screen contents.

## Local Operation

The app runs locally on your Mac. It starts adb and scrcpy installed on your
system, checks for an authorized USB-connected Android device, and opens a
mirror window.

Version 1.2.0 can optionally ask adb to launch Lingguang on the selected
Android device when started with the `--open-lingguang` command-line flag.
This action is local to the USB-connected device.

## Phone Screen Contents

Any phone content visible in the mirror window remains on your Mac unless you
manually record, screenshot, copy, or share it using other software.

Android Phone Mirror does not automatically save screenshots, videos,
contacts, messages, photos, account data, passwords, verification codes, or
payment information.

## Logs

The app may write a local troubleshooting log to:

```text
/tmp/android-phone-mirror-app.log
```

This log is intended for launch diagnostics. It may include command output
from adb or scrcpy, such as device connection status. It should not contain
phone screen contents.

## Network

Android Phone Mirror does not intentionally send data over the network. adb
and scrcpy behavior is governed by the versions installed on your Mac.

## Third-Party Tools

This release does not bundle adb, Android SDK Platform-Tools, or scrcpy. Users
install those dependencies separately.

## Contact

For privacy questions, contact the app publisher.
