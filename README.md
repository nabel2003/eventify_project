# 🎟️ Eventify

A modern mobile application built with **Flutter** and **Firebase** that allows users to discover events, book tickets, and manage their digital QR code passes.

## ✨ Features
* **Authentication:** Secure Email/Password login and registration via Firebase Auth.
* **Real-time Database:** Instant event updates using Cloud Firestore streams.
* **Smart Ticketing:** Automatic generation of unique QR codes for every booking via REST API.
* **Adaptive UI:** Fully functional Dark and Light mode using `ValueNotifier`.
* **Smooth UX:** Hero animations for seamless screen transitions.

## 📱 Screenshots & Demo
https://www.linkedin.com/posts/nbeel-al-natsheh_eventify-flutter-firebase-activity-7422600596777746432-zb1S?utm_source=share&utm_medium=member_desktop&rcm=ACoAAEr1LdMB3vW5Mv5iSIvvzTEERiuM1kmA8ZA

## 🛠️ Tech Stack
* **Frontend:** Flutter (Dart)
* **Backend:** Firebase (Auth, Firestore)
* **External API:** QR Server API, Picsum API

## 🚀 How to Run the Project
1. Clone the repository:
https://github.com/nabel2003/eventify_project.git
2. Install dependencies:
   `flutter pub get`
3. **Important:** To run this app, you will need to connect it to your own Firebase project by adding your own `google-services.json` file in `android/app/`.
4. Run the app:
   `flutter run`