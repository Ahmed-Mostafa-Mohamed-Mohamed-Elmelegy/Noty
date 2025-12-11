# 📝 Noty

A beautiful and modern note-taking app built with Flutter. Features a clean UI/UX, smooth animations, and local storage for your notes.

<p align="center">
  <img src="assets/icon/app_icon.png" width="150" alt="Noty App Icon">
</p>

## ✨ Features

- 📱 **Modern UI/UX** - Clean Material Design 3 with beautiful animations
- 🌓 **Dark Mode** - Seamless light/dark theme switching
- 🔍 **Search Notes** - Quick search through all your notes
- 📌 **Pin Notes** - Keep important notes at the top
- 🎨 **Color Coding** - Organize notes with 8 beautiful colors
- 💾 **Offline Storage** - All data stored locally using Hive
- ✨ **Smooth Animations** - Haptic feedback and visual effects
- 🗑️ **Swipe to Delete** - Easy note management

## 🛠️ Tech Stack

| Technology | Purpose |
|------------|---------|
| **Flutter** | Cross-platform UI framework |
| **Provider** | State management |
| **GetX** | Navigation & routing |
| **Hive** | Local NoSQL database |
| **Google Fonts** | Typography (Poppins) |

## 📁 Project Structure

```
lib/
├── core/
│   └── constants/
│       ├── app_colors.dart      # Color palette
│       ├── app_sizes.dart       # Spacing & sizing
│       ├── app_strings.dart     # Text constants
│       ├── app_theme.dart       # Theme configuration
│       └── constants.dart       # Barrel export
├── models/
│   ├── note_model.dart          # Note data model
│   ├── note_model.g.dart        # Hive type adapter
│   └── models.dart              # Barrel export
├── providers/
│   ├── note_provider.dart       # Notes state management
│   ├── theme_provider.dart      # Theme state management
│   └── providers.dart           # Barrel export
├── screens/
│   ├── home/
│   │   └── home_screen.dart     # Main notes list
│   ├── note/
│   │   └── add_edit_note_screen.dart  # Note editor
│   └── screens.dart             # Barrel export
├── services/
│   ├── hive_service.dart        # Hive initialization
│   └── note_repository.dart     # Data access layer
├── widgets/
│   ├── common/
│   │   ├── color_picker.dart    # Note color selector
│   │   ├── custom_button.dart   # Reusable button
│   │   ├── custom_text_field.dart   # Reusable text field
│   │   ├── empty_state.dart     # Empty notes placeholder
│   │   ├── loading_indicator.dart   # Loading spinner
│   │   ├── search_bar_widget.dart   # Search input
│   │   └── common.dart          # Barrel export
│   ├── note/
│   │   ├── note_card.dart       # Note list item
│   │   ├── notes_grid.dart      # Notes grid layout
│   │   ├── section_header.dart  # Section title
│   │   └── note.dart            # Barrel export
│   └── widgets.dart             # Barrel export
└── main.dart                    # App entry point
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (^3.9.0)
- Dart SDK
- Android Studio / VS Code
- Android Emulator or iOS Simulator

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/note_app.git
   cd note_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate Hive adapters** (if needed)
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

## 🎨 Customization

### Regenerate App Icons

If you want to customize the app icon:

1. Replace the icon files in `assets/icon/`:
   - `app_icon.png` (1024x1024) - Main app icon
   - `app_icon_foreground.png` (1024x1024) - Android adaptive icon foreground

2. Run the icon generator:
   ```bash
   dart run flutter_launcher_icons
   ```

### Regenerate Splash Screen

To customize the splash screen:

1. Update icon files in `assets/icon/`:
   - `splash_icon.png` (512x512) - Splash screen icon
   - `splash_branding.png` (200x50) - Branding text

2. Modify colors in `pubspec.yaml` under `flutter_native_splash`

3. Run the splash generator:
   ```bash
   dart run flutter_native_splash:create
   ```

## 📱 Supported Platforms

| Platform | Status |
|----------|--------|
| Android  | ✅ Supported |
| iOS      | ✅ Supported |
| Web      | ✅ Supported |
| Windows  | ✅ Supported |
| macOS    | ✅ Supported |
| Linux    | ✅ Supported |

## 🎯 Key Features Explained

### State Management (Provider)
- `NoteProvider` - Manages notes list, CRUD operations, search filtering
- `ThemeProvider` - Handles light/dark theme switching

### Navigation (GetX)
- Smooth Cupertino-style page transitions
- Simple navigation with `Get.to()` and `Get.back()`

### Local Storage (Hive)
- Fast, lightweight NoSQL database
- Automatic type adapters for Note model
- Persistent storage across app restarts

### UI/UX Features
- Long press on notes for haptic feedback with shimmer effect
- Color picker with smooth animations
- Search bar with focus animations
- Staggered grid layout for notes
- Pull-to-refresh functionality

## 🔧 Configuration

### Theme Colors

Primary color: `#6C5CE7` (Purple)

Modify colors in `lib/core/constants/app_colors.dart`

### Note Colors

8 preset colors available for notes:
- Coral, Amber, Lime, Sky, Lavender, Rose, Mint, Slate

## 📝 License

This project is open source and available under the [MIT License](LICENSE).

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the project
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📧 Contact

For questions or feedback, please open an issue on GitHub.

---

<p align="center">Made with ❤️ using Flutter</p>
