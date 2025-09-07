POS App
A Flutter-based Point of Sale (POS) application with SQLite for local storage and Firebase for authentication and data backup.
Features

User authentication (sign-up/login) with Firebase Authentication
Category management with SQLite
Product management with category foreign key and image support
Image uploads to Firebase Storage
Data backup to Firebase Firestore
Offline support with SQLite

Setup

Install Flutter: Follow instructions at flutter.dev.
Clone the repository: git clone <repo-url>
Install dependencies: flutter pub get
Set up Firebase:
Create a Firebase project at console.firebase.google.com.
Enable Authentication (Email/Password) and Firestore.
Run flutterfire configure to generate firebase_options.dart.


Run the app: flutter run

Dependencies

firebase_core, firebase_auth, cloud_firestore, firebase_storage
sqflite, path_provider
provider
image_picker
intl

Folder Structure

lib/models/: Data models (Category, Product)
lib/screens/: UI screens (SignUp, Login, Category, Inventory)
lib/services/: Database and Firebase logic
lib/providers/: State management
lib/widgets/: Reusable UI components
