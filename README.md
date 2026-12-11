# Hostel Manage — Owner App

Standalone Flutter mobile app for hostel/PG owners and managers, separate from the tenant-facing app (`pg-management-app`).

Consumes the existing `/api/pg/*` JWT-secured API in `HMS-admin`.

Package ID: `in.hostelmanage.owner`. Auth: phone + OTP via `/api/pg/auth/otp` (no password login for PG owners).

Firebase config files (`google-services.json`, `GoogleService-Info.plist`) still need to be added once the Android/iOS apps are registered under the `hostelmanage-16923` Firebase project.
