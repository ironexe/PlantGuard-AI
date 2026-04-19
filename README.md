# 🌿 PlantGuard-AI

An AI-powered mobile application for detecting plant diseases using on-device machine learning. Built with Flutter and TensorFlow Lite.

---

## 📱 Features

- 🔍 **Real-time disease detection** using a TFLite model (on-device, no internet required)
- 📷 **Camera & gallery** support for leaf scanning
- 📊 **Confidence score** and disease name display
- 💊 **Treatment recommendations** for each detected disease
- 🔐 **Authentication** (register / login) via Firebase
- 🕓 **Scan history** stored in Firestore
- 👤 **User profile** with scan statistics

---

## 🛠️ Prerequisites

Make sure the following are installed on your machine before starting:

| Tool | Version | Download |
|------|---------|----------|
| Flutter SDK | 3.22.0+ | https://flutter.dev/docs/get-started/install |
| Dart SDK | Included with Flutter | — |
| Android Studio **or** VS Code | Latest | https://code.visualstudio.com |
| Android SDK | API 31–36 | Via Android Studio SDK Manager |
| Git | Latest | https://git-scm.com |
| Java JDK | 17 | https://adoptium.net |

> **Note:** The app currently targets Android only. iOS support requires a Mac with Xcode.

---

## 📦 Installation

### 1. Clone the repository

```bash
git clone https://github.com/YOUR_USERNAME/plantguard_ai.git
cd plantguard_ai
```

### 2. Install Flutter dependencies

```bash
flutter pub get
```

### 3. Add the AI model files

The `.tflite` model and `labels.txt` are **not included** in the repository due to file size.

Download them from the shared Google Drive link provided by the project owner, then place them here:

```
plantguard_ai/
└── assets/
    └── models/
        ├── plant_disease_model.tflite   ← place here
        └── labels.txt                   ← place here
```

### 4. Set up Firebase

The `google-services.json` file is **not included** for security reasons.

**Option A — Use the project's existing Firebase (ask the project owner):**
- Request the `google-services.json` file from the project owner
- Place it at `android/app/google-services.json`

**Option B — Create your own Firebase project:**

1. Go to https://console.firebase.google.com
2. Create a new project
3. Add an Android app with package name: `com.example.plantguard_ai`
4. Download `google-services.json` → place at `android/app/google-services.json`
5. Enable the following services in Firebase Console:
   - **Authentication** → Sign-in method → Email/Password → Enable
   - **Firestore Database** → Create database → Start in test mode
6. In Firestore, create the following index (required for scan history ordering):
   - Collection: `scans`
   - Field: `scannedAt` — Descending

### 5. Connect your Android device

- Enable **Developer Options** on your phone:
  - Go to Settings → About Phone → tap **Build Number** 7 times
- Enable **USB Debugging** in Developer Options
- Connect your phone via USB

Verify it's detected:
```bash
flutter devices
```

You should see your device listed.

---

## ▶️ Running the App

```bash
flutter run
```

For a release build:
```bash
flutter build apk --release
```

The APK will be at:
```
build/app/outputs/flutter-apk/app-release.apk
```

---

## 🗂️ Project Structure

```
lib/
├── main.dart                        # Entry point
├── app.dart                         # Root widget + auth routing
├── core/
│   ├── theme.dart                   # Green theme, colors, typography
│   └── constants.dart               # Model path, labels, treatment map
├── models/
│   ├── diagnosis_result.dart        # Inference result model
│   └── scan_history.dart            # Firestore scan record model
├── services/
│   ├── classifier_service.dart      # TFLite model loading & inference
│   └── firebase_service.dart        # Auth + Firestore operations
├── providers/
│   ├── auth_provider.dart           # Authentication state
│   ├── diagnosis_provider.dart      # Scan/inference state
│   └── history_provider.dart        # Scan history state
└── features/
    ├── auth/
    │   ├── login_screen.dart
    │   └── register_screen.dart
    ├── home/
    │   └── home_screen.dart         # Home + bottom navigation
    ├── scanner/
    │   └── scanner_screen.dart      # Camera / gallery picker
    ├── results/
    │   └── results_bottom_sheet.dart
    ├── history/
    │   └── history_screen.dart
    └── profile/
        └── profile_screen.dart
```

---

## 🤖 Model Information

| Property | Value |
|----------|-------|
| Architecture | MobileNetV2 |
| Input size | 224 × 224 × 3 |
| Input type | float32 |
| Output type | float32 |
| Classes | 10 tomato disease classes |
| Training accuracy | ~91% |
| Format | TensorFlow Lite (.tflite) |

### Supported disease classes

| Label | Disease |
|-------|---------|
| `Tomato_Bacterial_spot` | Bacterial Spot |
| `Tomato_Early_blight` | Early Blight |
| `Tomato_healthy` | Healthy |
| `Tomato_Late_blight` | Late Blight |
| `Tomato_Leaf_Mold` | Leaf Mold |
| `Tomato_Septoria_leaf_spot` | Septoria Leaf Spot |
| `Tomato_Spider_mites_Two_spotted_spider_mite` | Spider Mites |
| `Tomato__Target_Spot` | Target Spot |
| `Tomato__Tomato_mosaic_virus` | Mosaic Virus |
| `Tomato__Tomato_YellowLeaf__Curl_Virus` | Yellow Leaf Curl Virus |

---

## ⚠️ Common Issues & Fixes

### `NDK not configured`
```bash
# Install the required NDK version
"%LOCALAPPDATA%\Android\Sdk\cmdline-tools\latest\bin\sdkmanager.bat" "ndk;28.2.13676358"
```

### `Failed to find target android-XX`
```bash
"%LOCALAPPDATA%\Android\Sdk\cmdline-tools\latest\bin\sdkmanager.bat" "platforms;android-36" "platforms;android-35" "platforms;android-34" "platforms;android-33" "platforms;android-31" "build-tools;35.0.0"
```

### `No google-services.json found`
Place the `google-services.json` file at `android/app/google-services.json`.  
Request this file from the project owner or create your own Firebase project (see step 4).

### `Model file not found`
Make sure `plant_disease_model.tflite` and `labels.txt` exist at `assets/models/`.  
These files must be downloaded separately (see step 3).

### Gradle build hangs / lock error
```bash
# Windows
Stop-Process -Name "java" -Force -ErrorAction SilentlyContinue
Remove-Item -Recurse -Force "android\.gradle"
flutter clean
flutter run
```

### App predicts everything incorrectly
Verify that `labels.txt` lines match the model's class index order exactly.  
Check using:
```python
# In the Colab training notebook
for name, index in sorted(train_data.class_indices.items(), key=lambda x: x[1]):
    print(f"{index}: {name}")
```

---

## 📋 Dependencies

```yaml
provider: ^6.1.1
camera: ^0.10.5+9
image_picker: ^1.0.7
permission_handler: ^11.3.0
tflite_flutter: ^0.10.4+2
image: ^4.1.7
firebase_core: ^3.3.0
firebase_auth: ^5.1.0
cloud_firestore: ^5.2.0
percent_indicator: ^4.2.3
google_fonts: ^6.2.1
intl: ^0.19.0
shared_preferences: ^2.3.1
```

---

## 👥 Team

| Name | Role |
|------|------|
| 4chr4f | Lead Developer |
| — | — |
| — | — |

---

## 📄 License

This project was developed as part of an academic project.  
Dataset: [PlantVillage](https://www.kaggle.com/datasets/emmarex/plantdisease)

---

> Built with 💚 using Flutter + TensorFlow Lite
