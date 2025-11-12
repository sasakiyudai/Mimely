-- ============================================================
-- Mimely Core Schema
-- Meme generation app core database schema
-- ============================================================

-- Extend profiles table with additional columns
ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS display_name text,
  ADD COLUMN IF NOT EXISTS followers_count integer DEFAULT 0,
  ADD COLUMN IF NOT EXISTS following_count integer DEFAULT 0,
  ADD COLUMN IF NOT EXISTS media_count integer DEFAULT 0;

-- ============================================================
-- Media Assets (user uploaded source materials)
-- ============================================================
CREATE TABLE public.media_assets (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id uuid REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,

  -- File information
  storage_path text NOT NULL, -- Supabase Storage path
  file_type text NOT NULL CHECK (file_type IN ('image', 'video')),
  file_size bigint NOT NULL,
  duration integer, -- Video duration in seconds
  width integer,
  height integer,
  thumbnail_path text,

  -- Metadata
  created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
  updated_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- ============================================================
-- AI Filters (prompt templates)
-- ============================================================
CREATE TABLE public.filters (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  creator_id uuid REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,

  -- Filter information
  name text NOT NULL,
  description text,
  prompt_template text NOT NULL, -- AI prompt
  thumbnail_url text,
  category text, -- 'meme', 'artistic', 'animation', etc.

  -- AI configuration
  ai_provider text NOT NULL CHECK (ai_provider IN ('openai', 'replicate', 'runway', 'pika')),
  ai_model text NOT NULL, -- 'sora-1.0', 'stable-diffusion-xl', etc.
  settings jsonb DEFAULT '{}', -- AI parameters (strength, steps, etc.)

  -- Statistics
  used_count integer DEFAULT 0,
  like_count integer DEFAULT 0,
  trend_score decimal DEFAULT 0, -- Trend score calculated by algorithm

  -- Publication settings
  is_public boolean DEFAULT true,
  is_featured boolean DEFAULT false, -- Featured by admin

  -- Timestamps
  created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
  updated_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- ============================================================
-- Generated Media (AI-generated meme videos/images)
-- ============================================================
CREATE TABLE public.generated_media (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id uuid REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,

  -- Source material
  source_media_id uuid REFERENCES public.media_assets(id) ON DELETE SET NULL,

  -- Used filter
  filter_id uuid REFERENCES public.filters(id) ON DELETE SET NULL,
  custom_prompt text, -- Custom prompt if user edited the filter

  -- Generation result
  result_storage_path text NOT NULL,
  result_type text NOT NULL CHECK (result_type IN ('image', 'video')),
  thumbnail_path text,
  duration integer,
  width integer,
  height integer,

  -- AI generation info
  ai_provider text NOT NULL,
  ai_model text NOT NULL,
  generation_time integer, -- Generation time in seconds
  ai_metadata jsonb DEFAULT '{}', -- Metadata from AI API

  -- Status
  status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'processing', 'completed', 'failed')),
  error_message text,

  -- Engagement
  like_count integer DEFAULT 0,
  comment_count integer DEFAULT 0,
  remix_count integer DEFAULT 0,
  view_count integer DEFAULT 0,

  -- Publication
  is_public boolean DEFAULT true,

  -- Timestamps
  created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
  updated_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- ============================================================
-- Likes
-- ============================================================
CREATE TABLE public.likes (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id uuid REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,

  -- Like target (only one should be set)
  generated_media_id uuid REFERENCES public.generated_media(id) ON DELETE CASCADE,
  filter_id uuid REFERENCES public.filters(id) ON DELETE CASCADE,

  created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,

  -- User can like each content only once
  CONSTRAINT unique_like_generated_media UNIQUE (user_id, generated_media_id),
  CONSTRAINT unique_like_filter UNIQUE (user_id, filter_id),
  CONSTRAINT like_target_check CHECK (
    (generated_media_id IS NOT NULL AND filter_id IS NULL) OR
    (generated_media_id IS NULL AND filter_id IS NOT NULL)
  )
);

-- ============================================================
-- Comments
-- ============================================================
CREATE TABLE public.comments (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id uuid REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  generated_media_id uuid REFERENCES public.generated_media(id) ON DELETE CASCADE NOT NULL,

  content text NOT NULL,

  created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
  updated_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- ============================================================
-- Remixes (filter usage history)
-- ============================================================
CREATE TABLE public.remixes (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id uuid REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  filter_id uuid REFERENCES public.filters(id) ON DELETE CASCADE NOT NULL,
  generated_media_id uuid REFERENCES public.generated_media(id) ON DELETE CASCADE NOT NULL,

  created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,

  -- User can remix with same filter multiple times
  UNIQUE (user_id, filter_id, generated_media_id)
);

-- ============================================================
-- Follows
-- ============================================================
CREATE TABLE public.follows (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  follower_id uuid REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  following_id uuid REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,

  created_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL,

  -- Cannot follow self, no duplicate follows
  CONSTRAINT no_self_follow CHECK (follower_id != following_id),
  UNIQUE (follower_id, following_id)
);

-- ============================================================
-- Indexes
-- ============================================================

-- media_assets
CREATE INDEX idx_media_assets_user_id ON public.media_assets(user_id);
CREATE INDEX idx_media_assets_created_at ON public.media_assets(created_at DESC);

-- filters
CREATE INDEX idx_filters_creator_id ON public.filters(creator_id);
CREATE INDEX idx_filters_trend_score ON public.filters(trend_score DESC);
CREATE INDEX idx_filters_used_count ON public.filters(used_count DESC);
CREATE INDEX idx_filters_category ON public.filters(category);
CREATE INDEX idx_filters_is_public ON public.filters(is_public) WHERE is_public = true;

-- generated_media
CREATE INDEX idx_generated_media_user_id ON public.generated_media(user_id);
CREATE INDEX idx_generated_media_filter_id ON public.generated_media(filter_id);
CREATE INDEX idx_generated_media_created_at ON public.generated_media(created_at DESC);
CREATE INDEX idx_generated_media_status ON public.generated_media(status);
CREATE INDEX idx_generated_media_like_count ON public.generated_media(like_count DESC);

-- likes
CREATE INDEX idx_likes_user_id ON public.likes(user_id);
CREATE INDEX idx_likes_generated_media_id ON public.likes(generated_media_id);
CREATE INDEX idx_likes_filter_id ON public.likes(filter_id);

-- comments
CREATE INDEX idx_comments_generated_media_id ON public.comments(generated_media_id);
CREATE INDEX idx_comments_user_id ON public.comments(user_id);

-- remixes
CREATE INDEX idx_remixes_filter_id ON public.remixes(filter_id);
CREATE INDEX idx_remixes_user_id ON public.remixes(user_id);

-- follows
CREATE INDEX idx_follows_follower_id ON public.follows(follower_id);
CREATE INDEX idx_follows_following_id ON public.follows(following_id);

-- ============================================================
-- Row Level Security (RLS)
-- ============================================================

-- media_assets
ALTER TABLE public.media_assets ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their own media assets"
  ON public.media_assets FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own media assets"
  ON public.media_assets FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete their own media assets"
  ON public.media_assets FOR DELETE
  USING (auth.uid() = user_id);

-- filters
ALTER TABLE public.filters ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Public filters are viewable by everyone"
  ON public.filters FOR SELECT
  USING (is_public = true OR auth.uid() = creator_id);

CREATE POLICY "Users can insert their own filters"
  ON public.filters FOR INSERT
  WITH CHECK (auth.uid() = creator_id);

CREATE POLICY "Users can update their own filters"
  ON public.filters FOR UPDATE
  USING (auth.uid() = creator_id);

CREATE POLICY "Users can delete their own filters"
  ON public.filters FOR DELETE
  USING (auth.uid() = creator_id);

-- generated_media
ALTER TABLE public.generated_media ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Public generated media are viewable by everyone"
  ON public.generated_media FOR SELECT
  USING (is_public = true OR auth.uid() = user_id);

CREATE POLICY "Users can insert their own generated media"
  ON public.generated_media FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own generated media"
  ON public.generated_media FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own generated media"
  ON public.generated_media FOR DELETE
  USING (auth.uid() = user_id);

-- likes
ALTER TABLE public.likes ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Likes are viewable by everyone"
  ON public.likes FOR SELECT
  USING (true);

CREATE POLICY "Users can insert their own likes"
  ON public.likes FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete their own likes"
  ON public.likes FOR DELETE
  USING (auth.uid() = user_id);

-- comments
ALTER TABLE public.comments ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Comments are viewable by everyone"
  ON public.comments FOR SELECT
  USING (true);

CREATE POLICY "Users can insert their own comments"
  ON public.comments FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own comments"
  ON public.comments FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own comments"
  ON public.comments FOR DELETE
  USING (auth.uid() = user_id);

-- remixes
ALTER TABLE public.remixes ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Remixes are viewable by everyone"
  ON public.remixes FOR SELECT
  USING (true);

CREATE POLICY "Users can insert their own remixes"
  ON public.remixes FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- follows
ALTER TABLE public.follows ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Follows are viewable by everyone"
  ON public.follows FOR SELECT
  USING (true);

CREATE POLICY "Users can insert their own follows"
  ON public.follows FOR INSERT
  WITH CHECK (auth.uid() = follower_id);

CREATE POLICY "Users can delete their own follows"
  ON public.follows FOR DELETE
  USING (auth.uid() = follower_id);

-- ============================================================
-- Trigger Functions
-- ============================================================

-- Auto-update updated_at
CREATE OR REPLACE FUNCTION public.handle_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Set triggers
CREATE TRIGGER handle_media_assets_updated_at
  BEFORE UPDATE ON public.media_assets
  FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

CREATE TRIGGER handle_filters_updated_at
  BEFORE UPDATE ON public.filters
  FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

CREATE TRIGGER handle_generated_media_updated_at
  BEFORE UPDATE ON public.generated_media
  FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

CREATE TRIGGER handle_comments_updated_at
  BEFORE UPDATE ON public.comments
  FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

-- Update like count for generated_media
CREATE OR REPLACE FUNCTION public.increment_generated_media_like_count()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.generated_media_id IS NOT NULL THEN
    UPDATE public.generated_media
    SET like_count = like_count + 1
    WHERE id = NEW.generated_media_id;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION public.decrement_generated_media_like_count()
RETURNS TRIGGER AS $$
BEGIN
  IF OLD.generated_media_id IS NOT NULL THEN
    UPDATE public.generated_media
    SET like_count = GREATEST(like_count - 1, 0)
    WHERE id = OLD.generated_media_id;
  END IF;
  RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER increment_generated_media_likes
  AFTER INSERT ON public.likes
  FOR EACH ROW EXECUTE FUNCTION public.increment_generated_media_like_count();

CREATE TRIGGER decrement_generated_media_likes
  AFTER DELETE ON public.likes
  FOR EACH ROW EXECUTE FUNCTION public.decrement_generated_media_like_count();

-- Update like count for filters
CREATE OR REPLACE FUNCTION public.increment_filter_like_count()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.filter_id IS NOT NULL THEN
    UPDATE public.filters
    SET like_count = like_count + 1
    WHERE id = NEW.filter_id;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION public.decrement_filter_like_count()
RETURNS TRIGGER AS $$
BEGIN
  IF OLD.filter_id IS NOT NULL THEN
    UPDATE public.filters
    SET like_count = GREATEST(like_count - 1, 0)
    WHERE id = OLD.filter_id;
  END IF;
  RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER increment_filter_likes
  AFTER INSERT ON public.likes
  FOR EACH ROW EXECUTE FUNCTION public.increment_filter_like_count();

CREATE TRIGGER decrement_filter_likes
  AFTER DELETE ON public.likes
  FOR EACH ROW EXECUTE FUNCTION public.decrement_filter_like_count();

-- Update comment count
CREATE OR REPLACE FUNCTION public.increment_comment_count()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE public.generated_media
  SET comment_count = comment_count + 1
  WHERE id = NEW.generated_media_id;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION public.decrement_comment_count()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE public.generated_media
  SET comment_count = GREATEST(comment_count - 1, 0)
  WHERE id = OLD.generated_media_id;
  RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER increment_comments
  AFTER INSERT ON public.comments
  FOR EACH ROW EXECUTE FUNCTION public.increment_comment_count();

CREATE TRIGGER decrement_comments
  AFTER DELETE ON public.comments
  FOR EACH ROW EXECUTE FUNCTION public.decrement_comment_count();

-- Update remix count
CREATE OR REPLACE FUNCTION public.increment_remix_count()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE public.generated_media
  SET remix_count = remix_count + 1
  WHERE id = NEW.generated_media_id;

  UPDATE public.filters
  SET used_count = used_count + 1
  WHERE id = NEW.filter_id;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER increment_remixes
  AFTER INSERT ON public.remixes
  FOR EACH ROW EXECUTE FUNCTION public.increment_remix_count();

-- Update follow count
CREATE OR REPLACE FUNCTION public.increment_follow_count()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE public.profiles
  SET followers_count = followers_count + 1
  WHERE id = NEW.following_id;

  UPDATE public.profiles
  SET following_count = following_count + 1
  WHERE id = NEW.follower_id;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION public.decrement_follow_count()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE public.profiles
  SET followers_count = GREATEST(followers_count - 1, 0)
  WHERE id = OLD.following_id;

  UPDATE public.profiles
  SET following_count = GREATEST(following_count - 1, 0)
  WHERE id = OLD.follower_id;

  RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER increment_follows
  AFTER INSERT ON public.follows
  FOR EACH ROW EXECUTE FUNCTION public.increment_follow_count();

CREATE TRIGGER decrement_follows
  AFTER DELETE ON public.follows
  FOR EACH ROW EXECUTE FUNCTION public.decrement_follow_count();

-- Calculate trend score (expected to run periodically)
CREATE OR REPLACE FUNCTION public.calculate_trend_score()
RETURNS void AS $$
BEGIN
  UPDATE public.filters
  SET trend_score = (
    -- Emphasize recent usage (past 7 days)
    (SELECT COUNT(*) FROM public.remixes WHERE filter_id = filters.id AND created_at > now() - interval '7 days') * 10 +
    -- Like count
    like_count * 2 +
    -- Total usage count
    used_count
  ) *
  -- Boost new filters (within 30 days, 1.5x multiplier)
  CASE
    WHEN created_at > now() - interval '30 days' THEN 1.5
    ELSE 1.0
  END;
END;
$$ LANGUAGE plpgsql;
