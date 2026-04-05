# Catchy PR Titles
- **🚀 v1.2.0: Lightning Fast Startup, Biometric Unlock & Notes Feature**
- **✨ feat: App Launch Optimization, Fingerprint Security & Password Notes**
- **⚡️ Polish & Performance: Turbo Startup, Biometrics, & Classic Login Restored**

---

## Overview
This PR focuses on drastically improving the initial launch time of the application, adding highly requested functionality to the password entries, enhancing security with device biometrics, and streamlining the overall User Experience. The app version has been formally bumped to **v1.2.0**.

## 🔒 Security Enhancements
* **Biometric Unlock Integration:** The app now natively supports device biometrics. Users can utilize their device's built-in fingerprint scanner or facial recognition to securely and conveniently unlock the application instead of typing their PIN every time.

## 🚀 Performance Improvements
* **Non-blocking Startup:** Removed synchronous database and secure storage initializations (`HiveService.init()`) from `main()`. Initialization is now deferred and handled as a background task via the `AuthProvider`, eliminating the blank screen delay and making the app launch instantly.

## ✨ New Features & Functionality
* **"Notes" Field:** Introduced an optional `Notes` field to the `PasswordEntry` data model. Users can now add, edit, and view additional context or metadata for their saved passwords.

## 🎨 UI/UX Refinements & Reversions
* **Classic Login Restored:** Removed the experimental Panda widget and custom numeric keypad layout, reverting the `AuthScreen` to the much cleaner, classic system-keyboard layout and standard lock icon.
* **Streamlined Notifications:** Removed the intrusive "toastify" style floating popup that appeared when a new password was created to keep the UI visually clean.
* **Staggered Grid & Dialogs:** The `HomeScreen` utilizes a beautiful Masonry/Staggered Grid design, with frosted-glass (`BackdropFilter`) dialogs for viewing, adding, and editing passwords. 

## 🐛 Bug Fixes & Maintenance
* App version officially bumped to **1.2.0** in `pubspec.yaml`.
* Fixed UI clipping and keyboard overlap issues on the Edit/Add screens.