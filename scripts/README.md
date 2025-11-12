# 🎨 Mimely Demo Data Generation Scripts

Professional tools for generating high-quality demo data for the Mimely app.

## 📋 Contents

- **`generate_filter_thumbnails.py`** - Generate beautiful filter thumbnail images using OpenAI DALL-E 3
- **`../supabase/seed_demo_data.sql`** - Professional demo data SQL script

## 🚀 Quick Start

### 1. Generate Filter Thumbnails

This script creates professional thumbnail images for all filters using DALL-E 3.

```bash
# Make script executable
chmod +x generate_filter_thumbnails.py

# Install required packages
pip install requests

# Run the generator
python generate_filter_thumbnails.py
```

**What it does:**
- ✨ Generates 10 unique, high-quality filter thumbnails
- 🎨 Uses DALL-E 3 HD quality
- 📁 Saves images to `generated_thumbnails/` directory
- 📄 Creates a `results.json` with image URLs

**Output:**
```
generated_thumbnails/
├── filter-001-thumbnail.png  # Epic Movie Poster
├── filter-002-thumbnail.png  # Anime Character
├── filter-003-thumbnail.png  # Retro 80s Vibe
├── ...
└── results.json
```

### 2. Upload to Supabase Storage

After generating thumbnails:

```bash
# Navigate to Supabase project
cd ../supabase

# Upload thumbnails to storage (manually via Supabase Dashboard)
# Or use Supabase CLI:
supabase storage cp generated_thumbnails/*.png supabase://filter-thumbnails/
```

### 3. Load Demo Data

```bash
# From the supabase directory
psql -h <your-db-host> -U postgres -d postgres -f seed_demo_data.sql

# Or using Supabase CLI
supabase db reset  # This will also run migrations and seed data
```

## 📊 Demo Data Includes

### 👥 Users (5 profiles)
- **Sarah Chen** (@demo_sarah) - AI meme artist, 15.4K followers
- **Alex Thompson** (@demo_alex) - Meme Master, 8.9K followers
- **Maya Rodriguez** (@demo_maya) - Digital creator, 12.6K followers
- **Jordan Lee** (@demo_jordan) - Tech + Humor, 6.2K followers
- **Emma Wilson** (@demo_emma) - Content creator, 19.8K followers

### 🎨 Filters (10 trending)
1. **Epic Movie Poster** 🎬 - #1 trending (187K score)
2. **Anime Character** 🎌 - #2 trending (142K score)
3. **Retro 80s Vibe** 🌆 - #3 trending (115K score)
4. **Renaissance Painting** 🎨
5. **Cyberpunk Future** 🌃
6. **Pixar Character** 🎭
7. **Street Art Graffiti** 🎨
8. **Dreamy Watercolor** 🌸
9. **Comic Book Hero** 💥
10. **Vintage Polaroid** 📷

### 📸 Generated Media (6 samples)
- High-quality AI-generated examples
- Realistic engagement stats (likes, comments, views)
- Professional result images

### 💬 Engagement
- 9 authentic, engaging comments
- Multiple likes across users and content
- Follow relationships between users
- Remix/usage tracking

## 🎯 Why This Data?

### Professional Quality
- **Realistic Numbers** - Engagement metrics follow actual social media patterns
- **Diverse Content** - Mix of artistic styles and meme categories
- **Active Community** - Users interact with each other naturally
- **Trending Algorithm** - Properly calculated trend scores

### Perfect for Demos
- **Immediate Visual Impact** - App looks populated and active
- **Show All Features** - Comments, likes, follows, remixes all work
- **Test Data** - Safe to delete/reset anytime
- **Scalable** - Easy to add more data using the same patterns

## 🔧 Customization

### Add More Filters

Edit `generate_filter_thumbnails.py` and add to the `FILTERS` array:

```python
{
    "id": "filter-011",
    "name": "Your Filter Name",
    "prompt": "Your DALL-E 3 prompt here, 1:1 square format"
}
```

### Modify Demo Users

Edit `seed_demo_data.sql` in the "Demo Users" section:

```sql
INSERT INTO profiles (id, username, full_name, ...) VALUES
('new-user-id', 'username', 'Full Name', ...);
```

## 💡 Pro Tips

1. **API Rate Limits** - Script includes 2-second delays between requests
2. **Cost** - Each DALL-E 3 HD image costs ~$0.08 (total ~$0.80 for all 10)
3. **Quality** - Use "hd" quality for best results
4. **Backup** - Save generated images before regenerating
5. **Testing** - Test with 1-2 images first before generating all

## 🐛 Troubleshooting

### API Key Issues
```bash
# Verify your API key
echo $OPENAI_API_KEY

# Or update in generate_filter_thumbnails.py directly
```

### Network Errors
- Check internet connection
- Verify OpenAI API status
- Increase timeout values if needed

### Database Errors
- Ensure migrations are run first
- Check unique constraint violations
- Verify user IDs match in all tables

## 📚 Resources

- [OpenAI DALL-E 3 Documentation](https://platform.openai.com/docs/guides/images)
- [Supabase Storage Documentation](https://supabase.com/docs/guides/storage)
- [Supabase CLI Reference](https://supabase.com/docs/reference/cli)

## ✨ Result

After running these scripts, your Mimely app will have:
- ✅ 5 realistic demo users with profiles
- ✅ 10 trending filters with beautiful thumbnails
- ✅ 6 sample generated media
- ✅ Realistic engagement (comments, likes, follows)
- ✅ Active community feel
- ✅ Ready for screenshots and demos!

Happy meme creating! 🎭
