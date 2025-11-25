# BooksReader App

## Overview

**BooksReader** is a feature-rich, cross-platform Flutter application designed for avid readers who want to manage, track, and analyze their e-book reading habits. The app provides a seamless reading experience with advanced tools for organizing and understanding your reading patterns.

Whether you're a casual reader or a book enthusiast, BooksReader transforms how you interact with your digital library by combining powerful reading capabilities with intelligent analytics.

## Key Features

### 📚 **Library Management**
- Browse, search, and sort your e-book collection with ease
- Organize books by title, author, or custom categories
- Quick access to recently read books
- Support for multiple file formats: PDF, EPUB, and TXT

### 📖 **Rich Reading Experience**
- Smooth, responsive page navigation and turning
- Dark mode support for comfortable reading in any lighting
- Text selection and highlighting capabilities
- Customizable font sizes and reading preferences
- Persist your reading position across sessions

### 📊 **Reading Analytics**
- Track your reading progress with detailed statistics
- View insights over multiple time periods: daily, weekly, monthly, and yearly
- Monitor reading habits and trends
- Get motivated with reading milestones and achievements

### 🔐 **User Authentication**
- Secure sign-in and sign-up powered by Clerk SDK
- Multi-account support with personalized libraries
- Cloud-based synchronization across devices (planned)

### 🔖 **Bookmarks & Highlights**
- Save bookmarks for quick access to important passages
- Create and manage highlights with custom notes
- Persistent storage of all reading annotations
- Export annotations for external use

### 🎨 **Responsive Design**
- Optimized for Android devices (mobile-first approach)
- Touch-friendly interface with intuitive navigation
- Adaptive layouts for various screen sizes

## Getting Started

### 1. Prerequisites

Before you begin, ensure you have the following installed:

- **Flutter SDK** (>=3.19) – [Install Flutter](https://flutter.dev/docs/get-started/install)
- **Dart SDK** (>=3.2) – included with Flutter
- **Android SDK** or **Android Studio** with emulator
- **Git** for cloning the repository
- A code editor (VS Code, Android Studio, or IntelliJ IDEA)

### 2. Clone the Repository

```bash
git clone https://github.com/your-org/BooksReader.git
cd BooksReader/booksreader_app
```

### 3. Install Dependencies

Fetch all required packages and dependencies:

```bash
flutter pub get
```

### 4. Environment Configuration

Set up your environment variables by creating or updating your `.env` file with Clerk authentication credentials:

```env
CLERK_PUBLISHABLE_KEY=your_key_here
CLERK_SECRET_KEY=your_key_here
```

### 5. Run the Application

Launch the app on your connected Android device or emulator:

```bash
flutter run
```

For specific device targeting:

```bash
flutter run -d <device_id>
```

## Configuration

### Clerk Authentication Setup

BooksReader uses **Clerk** for secure user authentication. Follow these steps:

1. Create a Clerk account at [clerk.com](https://clerk.com)
2. Create a new Clerk application
3. Copy your **Publishable Key** and **Secret Key**
4. Add them to your `.env` file:

```env
CLERK_PUBLISHABLE_KEY=your_publishable_key_here
CLERK_SECRET_KEY=your_secret_key_here
```

### Build Configuration

The app includes platform-specific build configurations:

- **Android**: `android/app/build.gradle.kts`
- **iOS**: `ios/Runner.xcodeproj` (for future support)
- **Web**: `web/` (for future support)
- **Desktop**: `windows/`, `linux/`, `macos/` (for future support)

## Project Structure

```
lib/
├── main.dart                 # Application entry point
├── core/                     # Core functionality and utilities
│   ├── services/            # API and external services
│   ├── models/              # Data models
│   └── widgets/             # Reusable widgets
├── features/                # Feature modules
│   ├── library/             # Library management
│   ├── reader/              # Reading experience
│   ├── analytics/           # Reading statistics
│   ├── auth/                # Authentication
│   └── bookmarks/           # Bookmarks & highlights
```

## Dependencies

Key packages used in this project:

- **flutter_inappwebview** – Web view for reading content
- **file_picker** – File selection for e-books
- **sqflite** – Local database for storing data
- **clerk_flutter** – Clerk authentication SDK
- **image_picker** – Image selection capabilities
- **permission_handler** – Runtime permissions management

For a complete list, see `pubspec.yaml`.

## Development

### Building for Android

```bash
flutter build apk          # Debug APK
flutter build apk --release  # Release APK
flutter build appbundle    # App Bundle for Play Store
```

### Running Tests

```bash
flutter test
```

### Code Analysis

```bash
flutter analyze
```

## Supported Platforms

| Platform | Status |
|----------|--------|
| Android  | ✅ Fully Supported |
| iOS      | 🔄 In Development |
| Web      | 🔄 Planned |
| Desktop  | 🔄 Future Release |

## Contributing

We welcome contributions! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License. See the LICENSE file for details.

## Support & Contact

For issues, feature requests, or questions:

- 📧 Email: support@booksreader.app
- 🐛 Issues: [GitHub Issues](https://github.com/your-org/BooksReader/issues)
- 💬 Discussions: [GitHub Discussions](https://github.com/your-org/BooksReader/discussions)

## Roadmap

- [ ] iOS app support
- [ ] Web application
- [ ] Cloud synchronization
- [ ] Social features (book clubs, recommendations)
- [ ] Advanced analytics dashboard
- [ ] Audiobook support
- [ ] Offline reading capabilities
- [ ] Dark mode enhancements
