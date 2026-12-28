# Hostel Manage — Owner App

Standalone Flutter mobile app for hostel/PG owners and managers, separate from the tenant-facing app (`pg-management-app`).

Consumes the existing `/api/pg/*` JWT-secured API in `HMS-admin`.

Package ID: `in.hostelmanage.owner`. Auth: phone + OTP via `/api/pg/auth/otp` (no password login for PG owners).

## Push notifications

Register the Android and iOS apps (`in.hostelmanage.owner`) in the `hostelmanage-16923` Firebase project and add its two files:

- `android/app/google-services.json`
- `ios/Runner/GoogleService-Info.plist` (also turn on *Push Notifications* for the target in Xcode)

Without them the app builds and works normally, just without push.

## Signing the Android release

Create `android/key.properties` (never commit it or the key):

```
storeFile=../owner-release.jks
storePassword=...
keyAlias=...
keyPassword=...
```

`storeFile` is relative to the `android` folder. Without this file a release build is not signed and can't be installed. An app that is already in the store must keep the key it was published with.
