# Mimely - Setup Guide

## Overview

Mimely is an AI-powered meme generation platform where users can upload their media (images/videos) and apply AI filters to create viral social media content. Built with Flutter and Supabase.

## Features

### ✅ Core Features Implemented

- **User Management**
  - Email/Password authentication
  - Google OAuth integration
  - Apple OAuth integration
  - Profile management (username, display name, bio, avatar)
  - Follow/unfollow users

- **Media Upload**
  - Upload images and videos
  - Gallery and camera support
  - Thumbnail generation
  - Cloud storage via Supabase

- **AI Generation**
  - Multiple AI providers (OpenAI, Replicate, Runway, Pika)
  - Custom filter/prompt system
  - Real-time generation status tracking
  - Edge Function integration

- **Social Features**
  - Feed with generated memes
  - Like and comment system
  - Remix functionality (reuse filters)
  - Share to external platforms
  - Download media
  - User profiles with stats

- **Discovery**
  - Trending filters (algorithmic ranking)
  - Search filters and users
  - Category-based browsing
  - Filter creation and sharing

- **UI/UX**
  - Monochrome design system
  - World-class polished interface
  - Smooth animations
  - Responsive layouts

## Prerequisites

- Flutter SDK (3.9.2 or higher)
- Dart SDK
- Supabase account
- Supabase CLI (for local development)
- AI API keys (OpenAI, Replicate, Runway, or Pika)

## Quick Start

### 1. Clone the Repository

```bash
git clone <repository-url>
cd Mimely
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Environment Configuration

Create a `.env` file in the project root:

```env
# Supabase
SUPABASE_URL=your_supabase_url
SUPABASE_ANON_KEY=your_supabase_anon_key
```

### 4. Supabase Setup

#### Option A: Local Development (Recommended)

```bash
# Start everything (Supabase + Edge Functions)
make dev

# Or start manually:
make supabase-start      # Start Supabase
make functions-serve     # Start Edge Functions (foreground)
```

The `make dev` command automatically:
- ✅ Starts Supabase (database, auth, storage, studio)
- ✅ Starts Edge Functions in background
- ✅ Shows all available endpoints

Check status:
```bash
make dev-status         # Check what's running
make logs-functions     # View Edge Function logs
```

#### Option B: Supabase Cloud

1. Create a new project at [supabase.com](https://supabase.com)
2. Copy your project URL and anon key
3. Run migrations:
   ```bash
   supabase link --project-ref your-project-ref
   supabase db push
   ```

### 5. Configure AI API Keys (Local Development)

For local Edge Function development, create `.env` file in `supabase/functions/`:

```bash
# Create functions env file
cat > supabase/functions/.env << EOF
OPENAI_API_KEY=your_openai_api_key
REPLICATE_API_KEY=your_replicate_api_key
RUNWAY_API_KEY=your_runway_api_key
PIKA_API_KEY=your_pika_api_key
EOF
```

**Note**: This file is gitignored for security.

### 6. Deploy Edge Functions (Production Only)

```bash
# Link to your Supabase project
supabase link --project-ref your-project-ref

# Deploy using Make
make functions-deploy

# Or deploy manually
supabase functions deploy generate-media

# Set production secrets
supabase secrets set OPENAI_API_KEY=your_key
supabase secrets set REPLICATE_API_KEY=your_key
supabase secrets set RUNWAY_API_KEY=your_key
supabase secrets set PIKA_API_KEY=your_key
```

### 7. Generate Code

```bash
# Generate JSON serialization and other generated files
dart run build_runner build --delete-conflicting-outputs

# Or use Make
make flutter-gen
```

### 8. Run the App

```bash
# iOS
flutter run -d ios

# Android
flutter run -d android

# Or use your IDE's run configuration
```

## Project Structure

```
lib/
├── core/
│   └── theme/              # Design system (colors, typography)
├── models/                 # Data models
│   ├── comment.dart
│   ├── filter.dart
│   ├── generated_media.dart
│   ├── media_asset.dart
│   └── user_profile.dart
├── providers/              # Riverpod providers
│   ├── repository_providers.dart
│   └── supabase_provider.dart
├── repositories/           # Data access layer
│   ├── auth_repository.dart
│   ├── filter_repository.dart
│   ├── generated_media_repository.dart
│   ├── media_asset_repository.dart
│   └── storage_repository.dart
├── screens/                # UI screens
│   ├── auth/              # Authentication screens
│   ├── create/            # Media upload and generation
│   ├── detail/            # Meme detail view
│   ├── feed/              # Main feed
│   ├── filters/           # Filter management
│   ├── profile/           # User profiles
│   ├── search/            # Search functionality
│   └── trends/            # Trending filters
├── services/              # Business logic
│   ├── ai_generation_service.dart
│   └── media_service.dart
└── widgets/               # Reusable components
    ├── comment_item.dart
    └── media_player.dart

supabase/
├── functions/
│   └── generate-media/    # AI generation Edge Function
└── migrations/            # Database schema
```

## Database Schema

### Core Tables

- `profiles` - User profiles with stats
- `media_assets` - Uploaded source media
- `filters` - AI filter/prompt definitions
- `generated_media` - AI-generated memes
- `comments` - User comments
- `likes` - Like tracking
- `follows` - User follow relationships
- `remixes` - Filter usage tracking

### Storage Buckets

- `media-assets` - Source images/videos
- `generated-media` - AI-generated outputs
- `thumbnails` - Preview thumbnails

## AI Provider Configuration

### OpenAI (DALL-E)

Currently used for image generation until Sora becomes publicly available.

```typescript
// Edge Function usage
const response = await fetch('https://api.openai.com/v1/images/generations', {
  method: 'POST',
  headers: {
    'Authorization': `Bearer ${OPENAI_API_KEY}`,
    'Content-Type': 'application/json',
  },
  body: JSON.stringify({
    model: 'dall-e-3',
    prompt: promptTemplate,
    n: 1,
    size: '1024x1024',
  }),
});
```

### Replicate

Versatile models for various effects.

```typescript
const prediction = await fetch('https://api.replicate.com/v1/predictions', {
  method: 'POST',
  headers: {
    'Authorization': `Token ${REPLICATE_API_KEY}`,
    'Content-Type': 'application/json',
  },
  body: JSON.stringify({
    version: modelVersion,
    input: { image: sourceUrl, prompt: promptTemplate },
  }),
});
```

### Runway & Pika

Video generation and transformation.

## Makefile Commands

### Development Workflow
```bash
make dev                 # Start everything (Supabase + Edge Functions)
make dev-stop            # Stop all services
make dev-status          # Check what's running
make dev-logs            # View all logs
```

### Edge Functions
```bash
make functions-serve     # Run Edge Functions (foreground)
make functions-deploy    # Deploy to production
make logs-functions      # View function logs
```

### Supabase
```bash
make supabase-start      # Start local Supabase
make supabase-stop       # Stop local Supabase
make supabase-status     # Check status
make supabase-reset      # Reset database
make open-studio         # Open Supabase Studio
```

### Flutter
```bash
make ios                 # Run on iOS
make android             # Run on Android
make flutter-gen         # Generate code
make flutter-clean       # Clean build cache
```

### All Commands
```bash
make help                # Show all available commands
```

## Development Workflow

### 1. Making Schema Changes

```bash
# Create a new migration
supabase migration new your_migration_name

# Edit the migration file in supabase/migrations/

# Apply migration
supabase db reset
```

### 2. Adding New Features

1. Create models in `lib/models/`
2. Generate serialization: `dart run build_runner build`
3. Implement repository in `lib/repositories/`
4. Add provider in `lib/providers/`
5. Create screens in `lib/screens/`
6. Update navigation as needed

### 3. Testing AI Generation

1. Create a test filter in the database or via the app
2. Upload a test image
3. Select the filter and start generation
4. Monitor Edge Function logs:
   ```bash
   supabase functions logs generate-media
   ```

## Troubleshooting

### Build Errors

```bash
# Clean and rebuild
flutter clean
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

### Supabase Connection Issues

- Check `.env` file configuration
- Verify Supabase project is running
- Check API keys are correct

### Edge Function Errors

```bash
# View logs
supabase functions logs generate-media

# Test locally
supabase functions serve generate-media

# Redeploy
supabase functions deploy generate-media
```

### iOS Build Issues

```bash
cd ios
pod deintegrate
pod install
cd ..
flutter clean
flutter run
```

## Production Deployment

### 1. Configure OAuth

- Set up Google OAuth in Google Cloud Console
- Configure Apple Sign In in Apple Developer Portal
- Add redirect URLs in Supabase dashboard

### 2. Update Environment

- Set production Supabase URL and keys
- Configure AI API keys in Supabase secrets
- Enable RLS policies for security

### 3. Build Release

```bash
# iOS
flutter build ipa

# Android
flutter build appbundle
```

## API Keys Required

- **Supabase**: Free tier available
- **OpenAI**: Pay-per-use (DALL-E 3)
- **Replicate**: Pay-per-use
- **Runway**: Subscription required
- **Pika**: API access required

## Performance Optimization

- Images are cached using `cached_network_image`
- Lazy loading for feeds with pagination
- Optimized database queries with indexes
- Edge Function for heavy AI operations
- Thumbnail generation for faster loading

## Security Considerations

- Row Level Security (RLS) enabled on all tables
- JWT-based authentication
- Storage bucket policies enforce user access
- API keys stored securely in Edge Function secrets
- Input validation on all user inputs

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Run tests and linting
5. Submit a pull request

## License

[Your License Here]

## Support

For issues and questions:
- GitHub Issues: [Repository Issues]
- Documentation: This file
- Supabase Docs: https://supabase.com/docs

---

Built with ❤️ using Flutter and Supabase
