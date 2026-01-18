# Project Street - Car Online Shop

A Flutter-based e-commerce application for browsing and purchasing car products with user authentication and admin management capabilities.

## Features

- **User Authentication**: Login and registration with Firebase
- **Product Browsing**: Browse car products with details and images
- **Shopping Cart**: Add/remove items and manage your shopping cart
- **User Orders**: View and track your orders
- **Admin Dashboard**: Manage products, inventory, and user orders
- **Secure Backend**: Firebase Firestore for data storage and Firebase Auth for security

## Prerequisites

Before you begin, make sure you have the following installed:

- [Flutter SDK](https://flutter.dev/docs/get-started/install) (version 3.7.2 or higher)
- [Dart SDK](https://dart.dev/get-dart) (comes with Flutter)
- [Git](https://git-scm.com/)
- An IDE like [VS Code](https://code.visualstudio.com/) or [Android Studio](https://developer.android.com/studio)

## Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd Flutter-Car-online-shop
   ```

2. **Get dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase** (Required)
   - Create a Firebase project at [Firebase Console](https://console.firebase.google.com/)
   - Download your `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
   - Place them in their respective directories:
     - Android: `android/app/`
     - iOS: `ios/Runner/`

4. **Run the app**
   ```bash
   flutter run
   ```

## Project Structure

```
lib/
├── main.dart              # Entry point and app configuration
├── login_page.dart        # User authentication screen
├── home_page.dart         # Main product browsing page
├── product_detail.dart    # Product details view
├── cart_page.dart         # Shopping cart management
├── admin_page.dart        # Admin dashboard
├── admin_settings.dart    # Admin settings and controls
├── user_util.dart         # User utility functions
├── admin_util.dart        # Admin utility functions
└── firebase_options.dart  # Firebase configuration
```

## Available Platforms

- ✅ Android
- ✅ iOS
- ✅ Web
- ✅ Windows
- ✅ macOS
- ✅ Linux

## Key Dependencies

- **firebase_core**: Firebase initialization
- **firebase_auth**: User authentication
- **cloud_firestore**: Database and data storage
- **shared_preferences**: Local data storage
- **http**: Network requests

## Getting Help

- [Flutter Documentation](https://docs.flutter.dev/)
- [Firebase Documentation](https://firebase.google.com/docs)
- [Dart Language Guide](https://dart.dev/guides)

## License

This project is open source and available under the MIT License.
