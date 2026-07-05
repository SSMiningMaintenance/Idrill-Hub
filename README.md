# Idrill Hub

A personal iOS app for managing drilling equipment files and documentation.

## Features

- 📱 Native SwiftUI app for iPhone
- 📸 Equipment photos and metadata
- ☁️ Cloud storage with Firebase
- 📁 Organized document management with categories:
  - Spare Parts
  - Workshop Manual
  - Operating Manual
  - Maintenance
  - Miscellaneous
- ⬆️ Easy file upload and download
- 🔍 Equipment browser with search

## Getting Started

### Prerequisites
- Xcode 14+
- iOS 15+
- CocoaPods (for Firebase)

### Setup

1. **Clone the repository**
   ```bash
   git clone https://github.com/SSMiningMaintenance/Idrill-Hub.git
   cd Idrill-Hub
   ```

2. **Install Firebase**
   ```bash
   cd ios-app
   pod install
   ```

3. **Setup Firebase**
   - Create a Firebase project at https://console.firebase.google.com
   - Download `GoogleService-Info.plist`
   - Add it to Xcode (target: Idrill Hub)
   - Enable Cloud Storage and Firestore

4. **Open in Xcode**
   ```bash
   open ios-app/IdrillHub.xcworkspace
   ```

5. **Build and Run**
   - Select your iPhone simulator or device
   - Press Cmd+R to run

## Project Structure

```
ios-app/
├── IdrillHub/
│   ├── App/
│   │   ├── IdrillHubApp.swift
│   │   └── AppDelegate.swift
│   ├── Models/
│   │   ├── Equipment.swift
│   │   └── Document.swift
│   ├── Views/
│   │   ├── ContentView.swift
│   │   ├── EquipmentListView.swift
│   │   ├── EquipmentDetailView.swift
│   │   ├── AddEquipmentView.swift
│   │   ├── DocumentListView.swift
│   │   └── DocumentUploadView.swift
│   ├── Services/
│   │   ├── FirebaseService.swift
│   │   └── StorageService.swift
│   └── Assets.xcassets
└── Podfile
```

## Document Categories

Each equipment can have documents organized in:
- **Spare Parts** - Parts lists, specifications
- **Workshop Manual** - Repair and assembly guides
- **Operating Manual** - User guides and instructions
- **Maintenance** - Service records, maintenance schedules
- **Miscellaneous** - Other relevant documents

## Usage

1. **Add Equipment**
   - Tap "+" button
   - Enter equipment name
   - Take or select a photo
   - Save

2. **Manage Documents**
   - Select an equipment
   - Choose a category
   - Upload documents (photos, PDFs, etc.)

3. **View Documents**
   - Browse by equipment
   - Organize by category
   - Download or share documents

## License

Personal use only

## Support

For questions or issues, please create an issue on GitHub.