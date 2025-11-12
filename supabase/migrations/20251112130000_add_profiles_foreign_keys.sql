-- Add explicit foreign key relationships from tables to profiles
-- This allows Supabase to understand the relationship for nested queries

-- Add foreign key constraint from generated_media.user_id to profiles.id
ALTER TABLE public.generated_media
DROP CONSTRAINT IF EXISTS generated_media_user_id_profiles_fkey;

ALTER TABLE public.generated_media
ADD CONSTRAINT generated_media_user_id_profiles_fkey
FOREIGN KEY (user_id) REFERENCES public.profiles(id) ON DELETE CASCADE;

-- Add foreign key constraint from comments.user_id to profiles.id
ALTER TABLE public.comments
DROP CONSTRAINT IF EXISTS comments_user_id_profiles_fkey;

ALTER TABLE public.comments
ADD CONSTRAINT comments_user_id_profiles_fkey
FOREIGN KEY (user_id) REFERENCES public.profiles(id) ON DELETE CASCADE;

-- Add foreign key constraint from messages.sender_id to profiles.id
ALTER TABLE public.messages
DROP CONSTRAINT IF EXISTS messages_sender_id_profiles_fkey;

ALTER TABLE public.messages
ADD CONSTRAINT messages_sender_id_profiles_fkey
FOREIGN KEY (sender_id) REFERENCES public.profiles(id) ON DELETE CASCADE;
