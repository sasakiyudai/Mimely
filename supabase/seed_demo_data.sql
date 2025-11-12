-- Mimely Demo Data
-- Professional, high-quality demo data for showcasing the app
-- Execute this after running all migrations

-- Clean existing demo data if any
DELETE FROM remixes WHERE user_id IN (
  SELECT id FROM profiles WHERE username LIKE 'demo_%'
);
DELETE FROM follows WHERE follower_id IN (
  SELECT id FROM profiles WHERE username LIKE 'demo_%'
);
DELETE FROM likes WHERE user_id IN (
  SELECT id FROM profiles WHERE username LIKE 'demo_%'
);
DELETE FROM comments WHERE user_id IN (
  SELECT id FROM profiles WHERE username LIKE 'demo_%'
);
DELETE FROM generated_media WHERE user_id IN (
  SELECT id FROM profiles WHERE username LIKE 'demo_%'
);
DELETE FROM filters WHERE creator_id IN (
  SELECT id FROM profiles WHERE username LIKE 'demo_%'
);
DELETE FROM media_assets WHERE user_id IN (
  SELECT id FROM profiles WHERE username LIKE 'demo_%'
);
DELETE FROM profiles WHERE username LIKE 'demo_%';

-- Delete from auth.users if exists (be careful in production!)
DELETE FROM auth.users WHERE email LIKE 'demo_%@mimely.app';

-- ============================================================
-- Demo Auth Users
-- ============================================================

-- Create auth users first (required for profiles foreign key)
INSERT INTO auth.users (
  id,
  instance_id,
  email,
  encrypted_password,
  email_confirmed_at,
  created_at,
  updated_at,
  raw_app_meta_data,
  raw_user_meta_data,
  is_super_admin,
  role,
  aud
) VALUES
(
  '11111111-1111-1111-1111-111111111111'::uuid,
  '00000000-0000-0000-0000-000000000000'::uuid,
  'demo_sarah@mimely.app',
  crypt('password123', gen_salt('bf')),
  NOW(),
  NOW() - INTERVAL '6 months',
  NOW(),
  '{"provider":"email","providers":["email"]}',
  '{"username":"demo_sarah","full_name":"Sarah Chen"}',
  false,
  'authenticated',
  'authenticated'
),
(
  '22222222-2222-2222-2222-222222222222'::uuid,
  '00000000-0000-0000-0000-000000000000'::uuid,
  'demo_alex@mimely.app',
  crypt('password123', gen_salt('bf')),
  NOW(),
  NOW() - INTERVAL '4 months',
  NOW(),
  '{"provider":"email","providers":["email"]}',
  '{"username":"demo_alex","full_name":"Alex Thompson"}',
  false,
  'authenticated',
  'authenticated'
),
(
  '33333333-3333-3333-3333-333333333333'::uuid,
  '00000000-0000-0000-0000-000000000000'::uuid,
  'demo_maya@mimely.app',
  crypt('password123', gen_salt('bf')),
  NOW(),
  NOW() - INTERVAL '5 months',
  NOW(),
  '{"provider":"email","providers":["email"]}',
  '{"username":"demo_maya","full_name":"Maya Rodriguez"}',
  false,
  'authenticated',
  'authenticated'
),
(
  '44444444-4444-4444-4444-444444444444'::uuid,
  '00000000-0000-0000-0000-000000000000'::uuid,
  'demo_jordan@mimely.app',
  crypt('password123', gen_salt('bf')),
  NOW(),
  NOW() - INTERVAL '3 months',
  NOW(),
  '{"provider":"email","providers":["email"]}',
  '{"username":"demo_jordan","full_name":"Jordan Lee"}',
  false,
  'authenticated',
  'authenticated'
),
(
  '55555555-5555-5555-5555-555555555555'::uuid,
  '00000000-0000-0000-0000-000000000000'::uuid,
  'demo_emma@mimely.app',
  crypt('password123', gen_salt('bf')),
  NOW(),
  NOW() - INTERVAL '7 months',
  NOW(),
  '{"provider":"email","providers":["email"]}',
  '{"username":"demo_emma","full_name":"Emma Wilson"}',
  false,
  'authenticated',
  'authenticated'
);

-- ============================================================
-- Demo Users (Profiles)
-- ============================================================

INSERT INTO profiles (id, username, full_name, display_name, avatar_url, bio, followers_count, following_count, media_count, created_at, updated_at) VALUES
(
  '11111111-1111-1111-1111-111111111111',
  'demo_sarah',
  'Sarah Chen',
  'Sarah 🎨',
  'https://i.pravatar.cc/300?img=5',
  'AI meme artist 🎭 | Creating viral content daily | Join my creative journey! ✨',
  15420,
  892,
  347,
  NOW() - INTERVAL '6 months',
  NOW()
),
(
  '22222222-2222-2222-2222-222222222222',
  'demo_alex',
  'Alex Thompson',
  'Alex | Meme Master',
  'https://i.pravatar.cc/300?img=12',
  'Meme connoisseur 🔥 | AI enthusiast | Making the internet funnier one meme at a time 😂',
  8935,
  1204,
  189,
  NOW() - INTERVAL '4 months',
  NOW()
),
(
  '33333333-3333-3333-3333-333333333333',
  'demo_maya',
  'Maya Rodriguez',
  'Maya R.',
  'https://i.pravatar.cc/300?img=9',
  'Digital creator 📱 | Trend setter | Passionate about AI art and memes 💫',
  12678,
  567,
  256,
  NOW() - INTERVAL '5 months',
  NOW()
),
(
  '44444444-4444-4444-4444-444444444444',
  'demo_jordan',
  'Jordan Lee',
  'Jordan 🚀',
  'https://i.pravatar.cc/300?img=14',
  'Tech + Humor = ❤️ | Always experimenting with new AI filters | Let''s create together!',
  6234,
  1876,
  143,
  NOW() - INTERVAL '3 months',
  NOW()
),
(
  '55555555-5555-5555-5555-555555555555',
  'demo_emma',
  'Emma Wilson',
  'Emma W',
  'https://i.pravatar.cc/300?img=45',
  'Content creator | AI + creativity = magic ✨ | Follow for daily meme inspiration 🎭',
  19876,
  432,
  421,
  NOW() - INTERVAL '7 months',
  NOW()
);

-- ============================================================
-- Trending Filters (AI Prompt Templates)
-- ============================================================

INSERT INTO filters (id, creator_id, name, description, prompt_template, thumbnail_url, category, ai_provider, ai_model, settings, used_count, like_count, trend_score, is_public, is_featured, created_at, updated_at) VALUES

-- #1 Most Trending
(
  '10000001-0000-0000-0000-000000000001'::uuid,
  '11111111-1111-1111-1111-111111111111'::uuid,
  'Epic Movie Poster',
  'Transform your photo into an epic Hollywood movie poster with dramatic lighting and cinematic effects',
  'Create a dramatic movie poster featuring {subject}, with epic cinematic lighting, bold typography, high contrast, professional color grading, and theatrical atmosphere. Style: Hollywood blockbuster poster.',
  'https://images.unsplash.com/photo-1594908900066-3f47337549d8?w=400&h=400&fit=crop',
  'artistic',
  'openai',
  'dall-e-3',
  '{"quality": "hd", "style": "vivid"}',
  15420,
  3847,
  187420.5,
  true,
  true,
  NOW() - INTERVAL '15 days',
  NOW()
),

-- #2
(
  '10000002-0000-0000-0000-000000000002'::uuid,
  '22222222-2222-2222-2222-222222222222'::uuid,
  'Anime Character',
  'Turn yourself into a stunning anime character with vibrant colors and expressive eyes',
  'Transform {subject} into a beautiful anime character with large expressive eyes, vibrant hair colors, dynamic pose, cel-shaded style, and manga-inspired aesthetics. Studio Ghibli meets modern anime quality.',
  'https://images.unsplash.com/photo-1613376023733-0a73315d9b06?w=400&h=400&fit=crop',
  'artistic',
  'openai',
  'dall-e-3',
  '{"quality": "hd", "style": "vivid"}',
  12890,
  2934,
  142890.0,
  true,
  true,
  NOW() - INTERVAL '12 days',
  NOW()
),

-- #3
(
  '10000003-0000-0000-0000-000000000003'::uuid,
  '33333333-3333-3333-3333-333333333333'::uuid,
  'Retro 80s Vibe',
  'Get that nostalgic 80s aesthetic with neon colors, VHS effects, and synthwave vibes',
  'Transform {subject} into an 80s retro aesthetic with neon colors, VHS glitch effects, vaporwave style, synthwave lighting, and nostalgic vintage vibes. Add geometric patterns and pastel gradients.',
  'https://images.unsplash.com/photo-1550684848-fac1c5b4e853?w=400&h=400&fit=crop',
  'meme',
  'openai',
  'dall-e-3',
  '{"quality": "hd"}',
  10567,
  2456,
  115670.0,
  true,
  true,
  NOW() - INTERVAL '10 days',
  NOW()
),

-- #4
(
  '10000004-0000-0000-0000-000000000004'::uuid,
  '44444444-4444-4444-4444-444444444444'::uuid,
  'Renaissance Painting',
  'Become a masterpiece with classical Renaissance painting style',
  'Recreate {subject} as a Renaissance painting with classical composition, oil painting texture, dramatic chiaroscuro lighting, golden age artistry, and museum-quality detail. Style of Raphael and Leonardo da Vinci.',
  'https://images.unsplash.com/photo-1578301978018-3005759f48f7?w=400&h=400&fit=crop',
  'artistic',
  'openai',
  'dall-e-3',
  '{"quality": "hd", "style": "natural"}',
  8934,
  2103,
  98340.0,
  true,
  false,
  NOW() - INTERVAL '8 days',
  NOW()
),

-- #5
(
  '10000005-0000-0000-0000-000000000005'::uuid,
  '55555555-5555-5555-5555-555555555555'::uuid,
  'Cyberpunk Future',
  'Enter a neon-lit cyberpunk world with futuristic tech and urban dystopia',
  'Transform {subject} into cyberpunk aesthetics with neon lighting, futuristic technology, urban dystopia, holographic effects, and high-tech low-life vibes. Blade Runner meets Ghost in the Shell.',
  'https://images.unsplash.com/photo-1550745165-9bc0b252726f?w=400&h=400&fit=crop',
  'artistic',
  'openai',
  'dall-e-3',
  '{"quality": "hd", "style": "vivid"}',
  7823,
  1876,
  85230.0,
  true,
  true,
  NOW() - INTERVAL '7 days',
  NOW()
),

-- #6
(
  '10000006-0000-0000-0000-000000000006'::uuid,
  '11111111-1111-1111-1111-111111111111'::uuid,
  'Pixar Character',
  'Become an adorable Pixar-style 3D animated character',
  'Transform {subject} into a Pixar-style 3D character with exaggerated features, glossy textures, vibrant colors, cute proportions, and that signature Pixar charm and personality.',
  'https://images.unsplash.com/photo-1620503374956-c942862f0372?w=400&h=400&fit=crop',
  'meme',
  'openai',
  'dall-e-3',
  '{"quality": "hd", "style": "vivid"}',
  6745,
  1654,
  73450.0,
  true,
  false,
  NOW() - INTERVAL '6 days',
  NOW()
),

-- #7
(
  '10000007-0000-0000-0000-000000000007'::uuid,
  '22222222-2222-2222-2222-222222222222'::uuid,
  'Street Art Graffiti',
  'Turn into bold street art with spray paint effects and urban edge',
  'Recreate {subject} as vibrant street art graffiti with spray paint textures, bold outlines, urban aesthetics, Banksy-inspired style, and contemporary street culture vibes.',
  'https://images.unsplash.com/photo-1579783902614-a3fb3927b6a5?w=400&h=400&fit=crop',
  'artistic',
  'openai',
  'dall-e-3',
  '{"quality": "hd"}',
  5923,
  1432,
  64230.0,
  true,
  false,
  NOW() - INTERVAL '5 days',
  NOW()
),

-- #8
(
  '10000008-0000-0000-0000-000000000008'::uuid,
  '33333333-3333-3333-3333-333333333333'::uuid,
  'Dreamy Watercolor',
  'Soft, dreamy watercolor painting with pastel colors',
  'Transform {subject} into a soft watercolor painting with flowing colors, gentle brush strokes, pastel tones, dreamy atmosphere, and artistic paper texture. Ethereal and peaceful aesthetic.',
  'https://images.unsplash.com/photo-1541961017774-22349e4a1262?w=400&h=400&fit=crop',
  'artistic',
  'openai',
  'dall-e-3',
  '{"quality": "hd", "style": "natural"}',
  5234,
  1298,
  56340.0,
  true,
  false,
  NOW() - INTERVAL '4 days',
  NOW()
),

-- #9
(
  '10000009-0000-0000-0000-000000000009'::uuid,
  '44444444-4444-4444-4444-444444444444'::uuid,
  'Comic Book Hero',
  'Become a superhero with dynamic comic book art style',
  'Transform {subject} into a comic book superhero with bold outlines, halftone dots, dynamic action pose, speech bubbles, and classic Marvel/DC comic art style. POW!',
  'https://images.unsplash.com/photo-1612036782180-6f0b6cd846fe?w=400&h=400&fit=crop',
  'meme',
  'openai',
  'dall-e-3',
  '{"quality": "hd", "style": "vivid"}',
  4876,
  1156,
  51760.0,
  true,
  false,
  NOW() - INTERVAL '3 days',
  NOW()
),

-- #10
(
  '10000010-0000-0000-0000-000000000010'::uuid,
  '55555555-5555-5555-5555-555555555555'::uuid,
  'Vintage Polaroid',
  'Nostalgic vintage photo with Polaroid camera aesthetics',
  'Transform {subject} into a vintage Polaroid photo with faded colors, warm tones, film grain, soft focus, instant camera aesthetics, and nostalgic 70s-90s vibe.',
  'https://images.unsplash.com/photo-1526170375885-4d8ecf77b99f?w=400&h=400&fit=crop',
  'meme',
  'openai',
  'dall-e-3',
  '{"quality": "standard"}',
  4523,
  1089,
  47730.0,
  true,
  false,
  NOW() - INTERVAL '2 days',
  NOW()
);

-- ============================================================
-- Sample Generated Media
-- ============================================================

-- Note: Using placeholder images from Unsplash
-- In production, these would be actual AI-generated results

INSERT INTO generated_media (id, user_id, filter_id, custom_prompt, result_storage_path, result_type, thumbnail_path, duration, width, height, ai_provider, ai_model, generation_time, status, like_count, comment_count, remix_count, view_count, is_public, created_at, updated_at) VALUES

-- Epic Movie Posters
(
  '20000001-0000-0000-0000-000000000001'::uuid,
  '11111111-1111-1111-1111-111111111111'::uuid,
  '10000001-0000-0000-0000-000000000001'::uuid,
  NULL,
  'generated-media/media-001.jpg',
  'image',
  'thumbnails/media-001-thumb.jpg',
  NULL,
  1024,
  1024,
  'openai',
  'dall-e-3',
  45,
  'completed',
  2847,
  156,
  89,
  15420,
  true,
  NOW() - INTERVAL '14 days',
  NOW()
),

-- Anime Character
(
  '20000002-0000-0000-0000-000000000002'::uuid,
  '22222222-2222-2222-2222-222222222222'::uuid,
  '10000002-0000-0000-0000-000000000002'::uuid,
  NULL,
  'generated-media/media-002.jpg',
  'image',
  'thumbnails/media-002-thumb.jpg',
  NULL,
  1024,
  1024,
  'openai',
  'dall-e-3',
  38,
  'completed',
  1923,
  98,
  67,
  10890,
  true,
  NOW() - INTERVAL '11 days',
  NOW()
),

-- Retro 80s
(
  '20000003-0000-0000-0000-000000000003'::uuid,
  '33333333-3333-3333-3333-333333333333'::uuid,
  '10000003-0000-0000-0000-000000000003'::uuid,
  NULL,
  'generated-media/media-003.jpg',
  'image',
  'thumbnails/media-003-thumb.jpg',
  NULL,
  1024,
  1024,
  'openai',
  'dall-e-3',
  42,
  'completed',
  1634,
  84,
  56,
  8934,
  true,
  NOW() - INTERVAL '9 days',
  NOW()
),

-- Renaissance
(
  '20000004-0000-0000-0000-000000000004'::uuid,
  '44444444-4444-4444-4444-444444444444'::uuid,
  '10000004-0000-0000-0000-000000000004'::uuid,
  NULL,
  'generated-media/media-004.jpg',
  'image',
  'thumbnails/media-004-thumb.jpg',
  NULL,
  1024,
  1024,
  'openai',
  'dall-e-3',
  51,
  'completed',
  1456,
  72,
  45,
  7234,
  true,
  NOW() - INTERVAL '7 days',
  NOW()
),

-- Cyberpunk
(
  '20000005-0000-0000-0000-000000000005'::uuid,
  '55555555-5555-5555-5555-555555555555'::uuid,
  '10000005-0000-0000-0000-000000000005'::uuid,
  NULL,
  'generated-media/media-005.jpg',
  'image',
  'thumbnails/media-005-thumb.jpg',
  NULL,
  1024,
  1024,
  'openai',
  'dall-e-3',
  47,
  'completed',
  1289,
  61,
  39,
  6823,
  true,
  NOW() - INTERVAL '6 days',
  NOW()
),

-- Pixar
(
  '20000006-0000-0000-0000-000000000006'::uuid,
  '11111111-1111-1111-1111-111111111111'::uuid,
  '10000006-0000-0000-0000-000000000006'::uuid,
  NULL,
  'generated-media/media-006.jpg',
  'image',
  'thumbnails/media-006-thumb.jpg',
  NULL,
  1024,
  1024,
  'openai',
  'dall-e-3',
  44,
  'completed',
  1123,
  54,
  34,
  5912,
  true,
  NOW() - INTERVAL '5 days',
  NOW()
);

-- ============================================================
-- Comments (Engaging and Realistic)
-- ============================================================

INSERT INTO comments (id, user_id, generated_media_id, content, created_at, updated_at) VALUES

-- Media 001 comments
('30000001-0000-0000-0000-000000000001'::uuid, '22222222-2222-2222-2222-222222222222'::uuid, '20000001-0000-0000-0000-000000000001'::uuid, 'This is absolutely FIRE! 🔥 The lighting is perfect!', NOW() - INTERVAL '13 days', NOW()),
('30000002-0000-0000-0000-000000000002'::uuid, '33333333-3333-3333-3333-333333333333'::uuid, '20000001-0000-0000-0000-000000000001'::uuid, 'Wow, I need to try this filter! How did you get such epic results?', NOW() - INTERVAL '13 days', NOW()),
('30000003-0000-0000-0000-000000000003'::uuid, '44444444-4444-4444-4444-444444444444'::uuid, '20000001-0000-0000-0000-000000000001'::uuid, 'This looks like an actual Hollywood poster! Amazing work 🎬', NOW() - INTERVAL '12 days', NOW()),

-- Media 002 comments
('30000004-0000-0000-0000-000000000004'::uuid, '11111111-1111-1111-1111-111111111111'::uuid, '20000002-0000-0000-0000-000000000002'::uuid, 'The anime style is on point! Love the colors ✨', NOW() - INTERVAL '10 days', NOW()),
('30000005-0000-0000-0000-000000000005'::uuid, '55555555-5555-5555-5555-555555555555'::uuid, '20000002-0000-0000-0000-000000000002'::uuid, 'Studio Ghibli vibes! This is so beautiful 😍', NOW() - INTERVAL '10 days', NOW()),

-- Media 003 comments
('30000006-0000-0000-0000-000000000006'::uuid, '22222222-2222-2222-2222-222222222222'::uuid, '20000003-0000-0000-0000-000000000003'::uuid, 'Taking me back to the 80s! The neon effects are sick 🌆', NOW() - INTERVAL '8 days', NOW()),
('30000007-0000-0000-0000-000000000007'::uuid, '44444444-4444-4444-4444-444444444444'::uuid, '20000003-0000-0000-0000-000000000003'::uuid, 'Vaporwave aesthetic perfection! 💜', NOW() - INTERVAL '8 days', NOW()),

-- Media 004 comments
('30000008-0000-0000-0000-000000000008'::uuid, '33333333-3333-3333-3333-333333333333'::uuid, '20000004-0000-0000-0000-000000000004'::uuid, 'This belongs in a museum! The detail is incredible 🎨', NOW() - INTERVAL '6 days', NOW()),
('30000009-0000-0000-0000-000000000009'::uuid, '55555555-5555-5555-5555-555555555555'::uuid, '20000004-0000-0000-0000-000000000004'::uuid, 'Renaissance master vibes! Love it!', NOW() - INTERVAL '6 days', NOW());

-- ============================================================
-- Likes
-- ============================================================

-- Distribute likes across users and media
INSERT INTO likes (id, user_id, generated_media_id, created_at)
SELECT
  gen_random_uuid(),
  user_id,
  media_id,
  NOW() - (RANDOM() * INTERVAL '14 days')
FROM (
  SELECT
    unnest(ARRAY['11111111-1111-1111-1111-111111111111'::uuid, '22222222-2222-2222-2222-222222222222'::uuid, '33333333-3333-3333-3333-333333333333'::uuid, '44444444-4444-4444-4444-444444444444'::uuid, '55555555-5555-5555-5555-555555555555'::uuid]) as user_id,
    unnest(ARRAY['20000001-0000-0000-0000-000000000001'::uuid, '20000002-0000-0000-0000-000000000002'::uuid, '20000003-0000-0000-0000-000000000003'::uuid, '20000004-0000-0000-0000-000000000004'::uuid, '20000005-0000-0000-0000-000000000005'::uuid, '20000006-0000-0000-0000-000000000006'::uuid]) as media_id
) as combinations
LIMIT 20;

-- ============================================================
-- Filter Likes
-- ============================================================

INSERT INTO likes (id, user_id, filter_id, created_at)
SELECT
  gen_random_uuid(),
  user_id,
  filter_id,
  NOW() - (RANDOM() * INTERVAL '14 days')
FROM (
  SELECT
    unnest(ARRAY['11111111-1111-1111-1111-111111111111'::uuid, '22222222-2222-2222-2222-222222222222'::uuid, '33333333-3333-3333-3333-333333333333'::uuid, '44444444-4444-4444-4444-444444444444'::uuid, '55555555-5555-5555-5555-555555555555'::uuid]) as user_id,
    unnest(ARRAY['10000001-0000-0000-0000-000000000001'::uuid, '10000002-0000-0000-0000-000000000002'::uuid, '10000003-0000-0000-0000-000000000003'::uuid, '10000004-0000-0000-0000-000000000004'::uuid, '10000005-0000-0000-0000-000000000005'::uuid]) as filter_id
) as combinations
LIMIT 15;

-- ============================================================
-- Follows (Social Network)
-- ============================================================

INSERT INTO follows (id, follower_id, following_id, created_at) VALUES
-- Sarah's followers
('40000001-0000-0000-0000-000000000001'::uuid, '22222222-2222-2222-2222-222222222222'::uuid, '11111111-1111-1111-1111-111111111111'::uuid, NOW() - INTERVAL '5 months'),
('40000002-0000-0000-0000-000000000002'::uuid, '33333333-3333-3333-3333-333333333333'::uuid, '11111111-1111-1111-1111-111111111111'::uuid, NOW() - INTERVAL '4 months'),
('40000003-0000-0000-0000-000000000003'::uuid, '44444444-4444-4444-4444-444444444444'::uuid, '11111111-1111-1111-1111-111111111111'::uuid, NOW() - INTERVAL '3 months'),
('40000004-0000-0000-0000-000000000004'::uuid, '55555555-5555-5555-5555-555555555555'::uuid, '11111111-1111-1111-1111-111111111111'::uuid, NOW() - INTERVAL '2 months'),

-- Alex's followers
('40000005-0000-0000-0000-000000000005'::uuid, '11111111-1111-1111-1111-111111111111'::uuid, '22222222-2222-2222-2222-222222222222'::uuid, NOW() - INTERVAL '4 months'),
('40000006-0000-0000-0000-000000000006'::uuid, '33333333-3333-3333-3333-333333333333'::uuid, '22222222-2222-2222-2222-222222222222'::uuid, NOW() - INTERVAL '3 months'),

-- Maya's followers
('40000007-0000-0000-0000-000000000007'::uuid, '11111111-1111-1111-1111-111111111111'::uuid, '33333333-3333-3333-3333-333333333333'::uuid, NOW() - INTERVAL '5 months'),
('40000008-0000-0000-0000-000000000008'::uuid, '22222222-2222-2222-2222-222222222222'::uuid, '33333333-3333-3333-3333-333333333333'::uuid, NOW() - INTERVAL '4 months'),
('40000009-0000-0000-0000-000000000009'::uuid, '44444444-4444-4444-4444-444444444444'::uuid, '33333333-3333-3333-3333-333333333333'::uuid, NOW() - INTERVAL '2 months'),

-- Jordan's followers
('40000010-0000-0000-0000-000000000010'::uuid, '55555555-5555-5555-5555-555555555555'::uuid, '44444444-4444-4444-4444-444444444444'::uuid, NOW() - INTERVAL '3 months'),

-- Emma's followers
('40000011-0000-0000-0000-000000000011'::uuid, '11111111-1111-1111-1111-111111111111'::uuid, '55555555-5555-5555-5555-555555555555'::uuid, NOW() - INTERVAL '6 months'),
('40000012-0000-0000-0000-000000000012'::uuid, '22222222-2222-2222-2222-222222222222'::uuid, '55555555-5555-5555-5555-555555555555'::uuid, NOW() - INTERVAL '5 months'),
('40000013-0000-0000-0000-000000000013'::uuid, '33333333-3333-3333-3333-333333333333'::uuid, '55555555-5555-5555-5555-555555555555'::uuid, NOW() - INTERVAL '4 months'),
('40000014-0000-0000-0000-000000000014'::uuid, '44444444-4444-4444-4444-444444444444'::uuid, '55555555-5555-5555-5555-555555555555'::uuid, NOW() - INTERVAL '3 months');

-- ============================================================
-- Remixes (Filter Usage Tracking)
-- ============================================================

INSERT INTO remixes (id, user_id, filter_id, generated_media_id, created_at)
SELECT
  gen_random_uuid(),
  (ARRAY['11111111-1111-1111-1111-111111111111'::uuid, '22222222-2222-2222-2222-222222222222'::uuid, '33333333-3333-3333-3333-333333333333'::uuid])[floor(random() * 3 + 1)],
  (ARRAY['10000001-0000-0000-0000-000000000001'::uuid, '10000002-0000-0000-0000-000000000002'::uuid, '10000003-0000-0000-0000-000000000003'::uuid, '10000004-0000-0000-0000-000000000004'::uuid, '10000005-0000-0000-0000-000000000005'::uuid])[floor(random() * 5 + 1)],
  (ARRAY['20000001-0000-0000-0000-000000000001'::uuid, '20000002-0000-0000-0000-000000000002'::uuid, '20000003-0000-0000-0000-000000000003'::uuid, '20000004-0000-0000-0000-000000000004'::uuid, '20000005-0000-0000-0000-000000000005'::uuid])[floor(random() * 5 + 1)],
  NOW() - (RANDOM() * INTERVAL '14 days')
FROM generate_series(1, 25);

-- ============================================================
-- Success Message
-- ============================================================

DO $$
BEGIN
  RAISE NOTICE '✅ Demo data loaded successfully!';
  RAISE NOTICE '📊 Created:';
  RAISE NOTICE '   - 5 demo users with profiles';
  RAISE NOTICE '   - 10 trending filters';
  RAISE NOTICE '   - 6 generated media samples';
  RAISE NOTICE '   - 9 engaging comments';
  RAISE NOTICE '   - Multiple likes, follows, and remixes';
  RAISE NOTICE '🎨 Your Mimely app is now ready to showcase!';
END $$;
