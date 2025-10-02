# MyCollections

A Flutter application to manage personal collections with categories (Books, Gadgets, Art, Tech).  
Implements authentication, CRUD, search, sorting, pagination, profile, and AWS S3 (LocalStack) image storage.

---

## Features

### Authentication

- Register and Login with validation
  - Username: only lowercase letters, numbers, underscore (`^[a-z0-9_]{3,20}$`)
  - Password: at least 8 characters, must include uppercase, lowercase, number, special char (`^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&]).{8,}$`)
- "Remember Me" option on both Register & Login
- Auto session restore on app restart
- Secure password storage with SHA-256 hashing

### Dashboard

- 4 categories: Books, Gadgets, Art, Tech
- Shows item counts per category (user-specific only)
- Pull-to-refresh updates counts
- Navigate into category items

### Items

- CRUD operations (Add, Edit, Delete)
- Pagination (infinite scroll)
- Live search in AppBar with clear option
- Sort by Date, Name, Value
- Item details: name, category, description, date, value, image
- Image upload via camera/gallery → stored in LocalStack S3

### Profile

- Shows logged-in user ID and Username
- Logout button (clears session)

### Image Handling

- Images uploaded to AWS S3 via LocalStack
- Displayed via `Image.network` in the app
- Permissions handled (Camera, Gallery, Storage)
- Graceful error handling with "Open Settings" dialog

---

## Tech Stack

- Flutter 3.x
- State Management: Flutter Bloc (Cubit)
- Routing: GoRouter
- Database: Drift (SQLite)
- Image Upload: LocalStack S3 (via HTTP PUT)
- Storage: SharedPreferences
- Permissions: permission_handler
- Image Picker: image_picker
- Hashing: crypto (SHA-256)

---

## Folder Structure

lib/
├── core/ # DB, Router, Theme, Utils, AWS LocalStack
├── features/
│ ├── auth/ # Login, Register, Auth Cubit
│ ├── dashboard/ # Dashboard Cubit + UI
│ ├── items/ # Items CRUD, Pagination, Search
│ └── profile/ # Profile screen (User ID, Logout)

---

## Setup Instructions

1. Install dependencies:
   flutter pub get
   flutter pub run build_runner build --delete-conflicting-outputs

2. Configure LocalStack (for S3 image storage):
   pip install localstack
   localstack start -d
   aws --endpoint-url=http://localhost:4566 s3 mb s3://mycollections-images
   aws --endpoint-url=http://localhost:4566 s3 ls

3. Configure Networking:

   - Android Emulator → http://10.0.2.2:4566
   - iOS Simulator / Desktop → http://localhost:4566
   - Real Device → use your PC LAN IP in:
     Env.endpointBase(overrideIp: "192.168.x.x")

4. Run the app:
   flutter run

---

## Build APK

To generate release APK:
flutter build apk --release

APK will be available at:
build/app/outputs/flutter-apk/app-release.apk

---

## Dummy Data

Each new registered user automatically receives two sample items in each category (Books, Gadgets, Art, Tech).

---

## Requirements Implemented

- Authentication with Remember Me
- Username & Password regex validation
- User-specific items and counts
- CRUD with Pagination, Search, Sort
- Profile screen with logout
- AWS S3 LocalStack image upload
- Refresh indicators
- Unfocus textfields on tap outside
- Dummy items seeded for each new user
