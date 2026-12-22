# Glamour Studio – Salon Management App 💇‍♀️

A Flutter-based salon management application designed to simplify daily salon operations through a clean and user-friendly interface.

## 📱 Project Overview

Glamour Studio is a salon management application developed using Flutter, Dart, and Firebase. It helps salon administrators manage salon information and daily activities in one place.

The application provides authentication, a dashboard, and record management functionality backed by Firebase.

## ✨ Features

- **User Authentication:** Secure login using Firebase Authentication.
- **Dashboard:** View salon management information in one place.
- **Customer Management:** Manage customer records.
- **Staff Management:** Maintain staff information.
- **Service Management:** Organize salon service records.
- **Appointment Management:** Manage appointment records.
- **Payment Management:** Maintain payment records.
- **Cloud Database:** Store and retrieve application data using Cloud Firestore.
- **Splash Screen:** Branded application startup experience.

## 🛠️ Technologies Used

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform UI development |
| Dart | Programming language |
| Firebase Authentication | User authentication |
| Cloud Firestore | Cloud database |
| Android Studio | Development environment |
| Git & GitHub | Version control |

## 📂 Project Structure

```text
lib/
├── auth/
│   ├── auth_gate.dart
│   └── login_screen.dart
├── core/
│   └── app_constants.dart
├── models/
│   └── field_spec.dart
├── screens/
│   ├── dashboard_screen.dart
│   ├── main_shell.dart
│   ├── records_screen.dart
│   └── splash_screen.dart
├── widgets/
│   ├── empty_state.dart
│   └── status_chip.dart
├── app.dart
├── firebase_options.dart
└── main.dart
```

## ⚙️ Installation and Setup

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code
- Firebase account

### 1. Clone the repository

```bash
git clone https://github.com/Akankshapokharkar21/glamour-studio-salon-management.git
```

### 2. Open the project directory

```bash
cd glamour-studio-salon-management/hair_saloon_management
```

### 3. Install dependencies

```bash
flutter pub get
```

### 4. Configure Firebase

Configure your own Firebase project and register the required platforms.

Ensure the required Firebase configuration files are available before running the application.

### 5. Run the application

```bash
flutter run
```

## 🔐 Security

- Firebase Authentication is used for login.
- Firestore Security Rules should restrict access to authorized users.
- Never commit Firebase service-account private keys or Android signing credentials.

## 👩‍💻 Developer

**Developed by:** Akanksha Pokharkar

**Project:** Glamour Studio – Salon Management App

**GitHub:** [Akankshapokharkar21](https://github.com/Akankshapokharkar21)

---

⭐ If you find this project useful, consider giving the repository a star!