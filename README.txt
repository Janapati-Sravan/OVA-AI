============================================================
  OVA AI HEALTH ASSISTANT
  AI-Based Mobile Application for PCOS/PCOD Detection
  Version 1.0 | April 2026
============================================================

  Ova AI Health Assistant is a Flutter-based mobile
  application designed for early detection and management
  of PCOS/PCOD using AI/ML techniques.

============================================================
  PROJECT OVERVIEW
============================================================

  This project focuses on improving women's healthcare by
  providing an AI-powered mobile solution for detecting
  PCOS/PCOD risk.

  The application allows users to:
    - Enter symptoms and health details
    - Analyze blood report values
    - Get AI-based risk prediction
    - Receive personalized recommendations
    - Track menstrual cycle
    - Interact with AI chatbot

  The system is designed to be simple, fast, and accessible.
============================================================
  WHAT YOU NEED BEFORE STARTING
============================================================

  You must install the following software:

    - Flutter SDK          (Required)
    - Android Studio       (Required for emulator & SDK)
    - Visual Studio Code   (Recommended IDE)

============================================================
  STEP-BY-STEP INSTALLATION GUIDE
============================================================

------------------------------------------------------------
STEP 1 —INSTALLING FLUTTER SDK
------------------------------------------------------------

  1. Open the downloaded Flutter ZIP file:
         flutter_windows_3.41.4-stable
               
  2. Right-click on the ZIP file and select:
         Extract All

  3. Extract the folder to:
         C:\flutter

  4. Add Flutter to PATH:
       - Press Win + R
       - Type: sysdm.cpl
       - Go to "Advanced" tab
       - Click "Environment Variables"
       - Under System Variables → Select "Path" → Click Edit
       - Click "New" and add:
             C:\flutter\bin

  5. Click OK to save all settings.

  To verify it worked:
    - Open Command Prompt (Win + R → type cmd → Enter)
    - Type:  flutter --version
    - You should see Flutter version details
------------------------------------------------------------
STEP 2 —INSTALLING ANDROID STUDIO
------------------------------------------------------------

  1. Open the INSTALLERS\ folder.

  2. Double-click:
         android-studio-panda2-windows.exe

  3. Click "Next" and keep default settings.

  4. Make sure these are selected:
         Android SDK
         Android Virtual Device

  5. Click "Install" and wait for completion.

  6. Click "Finish" to launch Android Studio.

  7. Open "SDK Manager" and install latest SDK.

  8. Open "AVD Manager" and create a virtual device.

  To verify it worked:
    - Open Android Studio
    - Check emulator runs successfully
------------------------------------------------------------
STEP 3 —INSTALLING VISUAL STUDIO CODE
------------------------------------------------------------

  1. Open the INSTALLERS\ folder.

  2. Double-click:
        VSCodeUserSetup-x64-1.117.0.exe

  3. Click "Next" and accept agreement.

  4. Select options:
         Add to PATH
         Create Desktop Icon

  5. Click "Install" and wait.

  6. Click "Finish".

  7. Open VS Code.

  8. Install extensions:
         Flutter
         Dart

  To verify it worked:
    - Open terminal in VS Code
    - Type: flutter doctor
------------------------------------------------------------
STEP 4 — Run SETUP.bat (IMPORTANT)
------------------------------------------------------------

  
  This step prepares your project environment.

  1. Go to project root folder

  2. Double-click:
       SETUP.bat

  3. It will automatically:
       - Check Flutter installation
       - Run flutter doctor
       - Install dependencies
       - Accept Android licenses
       - Clean project

  4. Wait until you see:
       "SETUP FINISHED SUCCESSFULLY"

  NOTE:
    Run SETUP.bat only once.
------------------------------------------------------------
STEP 5 — Run STARTUP.bat (AUTO START)
------------------------------------------------------------

  This script prepares and launches the app automatically.

  1. Double-click:
       STARTUP.bat

  2. It will:
       - Check connected devices
       - Ensure dependencies are ready
       - Start Flutter application

  Recommended for beginners.

------------------------------------------------------------
STEP 6 — Verify Setup
------------------------------------------------------------

  Open Command Prompt and run:
       flutter doctor

  Make sure all required components are installed.

------------------------------------------------------------
STEP 7 — Open Project
------------------------------------------------------------

  1. Open Visual Studio Code.

  2. Click:
       File → Open Folder

  3. Select your project folder (myapp).

------------------------------------------------------------
STEP 8 — Install Dependencies
------------------------------------------------------------

  In terminal, run:
       flutter pub get
------------------------------------------------------------
STEP 9 — Start Emulator
------------------------------------------------------------

  - Open Android Studio
  - Start Virtual Device

  OR connect real device


------------------------------------------------------------
STEP 10 — Run the Application
------------------------------------------------------------
  Double-click:
       START.bat

  In terminal, run:
       flutter run

  The app will start on emulator/device.
============================================================
  USING THE APP
============================================================

  - Open app
  - Click "Start Assessment"
  - Enter symptoms and health data
  - Upload blood report (optional)
  - View prediction results
  - Follow recommendations

============================================================
  HOW THE SYSTEM WORKS
============================================================

  The application follows these steps:

  1. User enters symptoms and health data
  2. Data is preprocessed in the application
  3. Machine Learning model analyzes input
  4. Risk score for PCOS/PCOD is generated
  5. Results are displayed to the user
  6. Recommendations and tips are provided

  Optional:
    - Chatbot provides guidance
    - Period tracker stores cycle data
============================================================
  APP FEATURES
============================================================

  - PCOS/PCOD risk prediction
  - Symptom-based analysis
  - Blood report evaluation
  - AI chatbot assistance
  - Period tracking
  - Health tips & recommendations
  - Notifications

============================================================
  PERFORMANCE
============================================================

  The application is optimized for smooth performance on
  both emulator and real Android devices.

  App startup time:
    - First launch:        5 – 10 seconds
    - Subsequent launches: 2 – 4 seconds

  Prediction response time:
    - Local processing:    < 2 seconds
    - With backend (if used): 2 – 5 seconds

  UI performance:
    - Smooth navigation with minimal lag
    - Fast screen transitions

  Resource usage:
    - RAM usage:           ~150MB – 300MB
    - Storage required:    ~100MB

  Testing performance:
    - Flutter test runtime: < 10 seconds
    - Analysis time:        < 5 seconds

  Note:
    Performance may vary depending on system hardware,
    emulator configuration, and background processes.
============================================================
  STOPPING THE APP
============================================================

  To stop the application:

  1. Go to the terminal window where the app is running

  2. Press:
       Ctrl + C

  3. Wait for the process to terminate

  4. Close the terminal window

  If using emulator:
    - Close the emulator manually from Android Studio

  Note:
    - Make sure all processes are stopped before restarting
    - If app does not stop, close terminal and reopen

============================================================
  PROJECT STRUCTURE
============================================================

  myapp\
  |
  +-- SETUP.bat          First-time setup script
  +-- START.bat          Launch application
  +-- README.txt         This file
  |
  +-- lib\
  |   +-- screens\        UI Screens
  |   +-- services\       Business logic
  |   +-- models\         Data models
  |   +-- widgets\        UI components
  |   +-- main.dart       Entry point
  |
  +-- android\            Android configuration
  +-- ios\                iOS configuration
  +-- pubspec.yaml        Dependencies
  +-- README.txt          This file
============================================================
  RUNNING THE TESTS
============================================================

  To test the application:

  1. Open Command Prompt

  2. Navigate to project folder:
       cd path\to\myapp

  3. Run Flutter tests:
       flutter test

  4. To check code issues:
       flutter analyze

  These tests verify:
    - UI components
    - Logic functions
    - App stability
============================================================
  TROUBLESHOOTING
============================================================

  Flutter not recognized?
    - Add Flutter to PATH
    - Restart system

  Emulator not working?
    - Enable virtualization
    - Use Android Studio AVD

  Dependency errors?
    Run:
       flutter clean
       flutter pub get

  App not running?
    Run:
       flutter doctor

============================================================
  IMPORTANT NOTE
============================================================

  This application is for educational purposes only.

  It does NOT replace medical diagnosis.
  Always consult a doctor.

============================================================
  FUTURE ENHANCEMENTS
============================================================

  - Cloud integration
  - Real-time doctor consultation
  - Advanced ML models
  - Multi-language support
  - Wearable integration

============================================================
   OVA AI HEALTH ASSISTANT
  Early Detection, Better Protection
============================================================