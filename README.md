# Mimely 🎭

**AI-Powered Meme Generation Platform**

Transform your photos and videos into viral social media content using cutting-edge AI technology. Built with Flutter and Supabase.

[![Flutter](https://img.shields.io/badge/Flutter-3.9.2-blue.svg)](https://flutter.dev/)
[![Supabase](https://img.shields.io/badge/Supabase-Powered-green.svg)](https://supabase.com/)

## ✨ Features

- 🎨 **AI-Powered Generation** - Create memes using OpenAI, Replicate, Runway, and Pika
- 📱 **Social Platform** - Share, like, comment, and remix content
- 🔍 **Smart Discovery** - Trending filters with algorithmic ranking
- 👥 **User Profiles** - Follow users, build your community
- 🎯 **Custom Filters** - Create and share your own AI prompts
- 📥 **Download & Share** - Export your creations to any platform
- 🌓 **Monochrome Design** - Clean, professional, world-class UI/UX

## 🚀 Quick Start

```bash
# Clone the repository
git clone <repository-url>
cd Mimely

# Install dependencies
flutter pub get

# Start development environment (Supabase + Edge Functions)
make dev

# Run the app
flutter run
# Or: make ios / make android
```

For detailed setup instructions, see **[SETUP.md](SETUP.md)**.

## 📱 Screenshots

[Add screenshots here]

## 🏗️ Architecture

```
lib/
├── core/          # Design system and theme
├── models/        # Data models
├── providers/     # State management (Riverpod)
├── repositories/  # Data access layer
├── screens/       # UI screens
├── services/      # Business logic
└── widgets/       # Reusable components

supabase/
├── functions/     # Edge Functions (AI generation)
└── migrations/    # Database schema
```

## 🛠️ Tech Stack

- **Frontend**: Flutter (Dart)
- **Backend**: Supabase (PostgreSQL, Auth, Storage)
- **State Management**: Riverpod
- **Navigation**: GoRouter
- **AI Providers**: OpenAI, Replicate, Runway, Pika
- **Media**: Image Picker, Video Player, Cached Network Image

## 📋 Prerequisites

- Flutter SDK 3.9.2+
- Dart SDK
- Supabase CLI
- AI API Keys (OpenAI, Replicate, Runway, or Pika)

## 📚 Documentation

- **[Setup Guide](SETUP.md)** - Complete setup and configuration instructions
- **[API Documentation](supabase/README.md)** - Edge Functions and API reference
- **[Database Schema](supabase/migrations/)** - Database structure and migrations

## 🎯 Core Features Implemented

✅ User authentication (Email, Google, Apple)
✅ Profile management with avatars
✅ Media upload (images & videos)
✅ AI generation with multiple providers
✅ Real-time feed with infinite scroll
✅ Comments and likes
✅ Follow/unfollow system
✅ Trending filters algorithm
✅ Search functionality
✅ Share and download
✅ Custom filter creation

## 🚧 Roadmap

- [ ] Notifications system
- [ ] Direct messaging
- [ ] Advanced analytics
- [ ] Video editing tools
- [ ] Collaborative filters
- [ ] Monetization features

## 🧪 Development

```bash
# Initial setup
make setup               # Install dependencies + start Supabase

# Development
make dev                 # Start Supabase + Edge Functions
make dev-stop            # Stop all services
make dev-status          # Check what's running

# Run app
make ios                 # Run on iOS simulator
make android             # Run on Android emulator

# Edge Functions
make logs-functions      # View Edge Function logs
make functions-deploy    # Deploy to production

# View all commands
make help
```

## 📦 Makefile Commands

### Development
- `make setup` - Initial setup (dependencies + Supabase)
- `make dev` - Start development environment
- `make ios` - Run on iOS simulator
- `make android` - Run on Android emulator

### Supabase
- `make supabase-start` - Start local Supabase
- `make supabase-stop` - Stop local Supabase
- `make supabase-status` - Check Supabase status
- `make open-studio` - Open Supabase Studio

### Database
- `make db-migration-new NAME=xxx` - Create new migration
- `make db-reset` - Reset database
- `make db-shell` - Open PostgreSQL shell

See `make help` for all commands.

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

[Your License Here]

## 🙏 Acknowledgments

- Built with [Flutter](https://flutter.dev/)
- Powered by [Supabase](https://supabase.com/)
- AI by OpenAI, Replicate, Runway, and Pika
- Design inspiration from world-class social platforms

## 📞 Support

- 📧 Email: [your-email]
- 🐛 Issues: [GitHub Issues](repository-issues-url)
- 📖 Docs: See [SETUP.md](SETUP.md)

---

**Made with ❤️ and AI**
