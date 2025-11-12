-- Chat Demo Data
-- Creates demo chats and messages for testing

-- Clean existing chat data
DELETE FROM messages WHERE chat_id IN (SELECT id FROM chats);
DELETE FROM chat_members;
DELETE FROM chats;

-- ============================================================
-- Create Direct Chats
-- ============================================================

-- Chat 1: Current user with Sarah
INSERT INTO chats (id, type, created_at, updated_at) VALUES
('c1111111-1111-1111-1111-111111111111'::uuid, 'direct', NOW() - INTERVAL '2 days', NOW() - INTERVAL '1 hour');

-- Chat 2: Current user with Alex
INSERT INTO chats (id, type, created_at, updated_at) VALUES
('c2222222-2222-2222-2222-222222222222'::uuid, 'direct', NOW() - INTERVAL '5 days', NOW() - INTERVAL '3 hours');

-- Chat 3: Current user with Maya
INSERT INTO chats (id, type, created_at, updated_at) VALUES
('c3333333-3333-3333-3333-333333333333'::uuid, 'direct', NOW() - INTERVAL '1 day', NOW() - INTERVAL '30 minutes');

-- ============================================================
-- Add Chat Members
-- ============================================================

-- Get current user ID (assumes first auth user)
DO $$
DECLARE
  current_user_id UUID;
BEGIN
  SELECT id INTO current_user_id FROM auth.users ORDER BY created_at LIMIT 1;

  -- Chat 1 members
  INSERT INTO chat_members (chat_id, user_id, joined_at, last_read_at) VALUES
  ('c1111111-1111-1111-1111-111111111111'::uuid, current_user_id, NOW() - INTERVAL '2 days', NOW() - INTERVAL '1 hour'),
  ('c1111111-1111-1111-1111-111111111111'::uuid, '11111111-1111-1111-1111-111111111111'::uuid, NOW() - INTERVAL '2 days', NOW());

  -- Chat 2 members
  INSERT INTO chat_members (chat_id, user_id, joined_at, last_read_at) VALUES
  ('c2222222-2222-2222-2222-222222222222'::uuid, current_user_id, NOW() - INTERVAL '5 days', NOW() - INTERVAL '3 hours'),
  ('c2222222-2222-2222-2222-222222222222'::uuid, '22222222-2222-2222-2222-222222222222'::uuid, NOW() - INTERVAL '5 days', NOW());

  -- Chat 3 members
  INSERT INTO chat_members (chat_id, user_id, joined_at, last_read_at) VALUES
  ('c3333333-3333-3333-3333-333333333333'::uuid, current_user_id, NOW() - INTERVAL '1 day', NOW() - INTERVAL '30 minutes'),
  ('c3333333-3333-3333-3333-333333333333'::uuid, '33333333-3333-3333-3333-333333333333'::uuid, NOW() - INTERVAL '1 day', NOW());
END $$;

-- ============================================================
-- Messages
-- ============================================================

-- Chat 1 messages (with Sarah)
INSERT INTO messages (id, chat_id, sender_id, content, message_type, created_at) VALUES
('m1111111-1111-0001-0000-000000000001'::uuid, 'c1111111-1111-1111-1111-111111111111'::uuid, '11111111-1111-1111-1111-111111111111'::uuid, 'Hey! Check out this epic filter I just created! 🎬', 'text', NOW() - INTERVAL '2 days'),
('m1111111-1111-0002-0000-000000000002'::uuid, 'c1111111-1111-1111-1111-111111111111'::uuid, '11111111-1111-1111-1111-111111111111'::uuid, NULL, 'meme', NOW() - INTERVAL '2 days' + INTERVAL '5 minutes');

DO $$
DECLARE
  current_user_id UUID;
BEGIN
  SELECT id INTO current_user_id FROM auth.users ORDER BY created_at LIMIT 1;

  INSERT INTO messages (id, chat_id, sender_id, content, message_type, created_at) VALUES
  ('m1111111-1111-0003-0000-000000000003'::uuid, 'c1111111-1111-1111-1111-111111111111'::uuid, current_user_id, 'Wow, that looks amazing! 🔥', 'text', NOW() - INTERVAL '2 days' + INTERVAL '10 minutes'),
  ('m1111111-1111-0004-0000-000000000004'::uuid, 'c1111111-1111-1111-1111-111111111111'::uuid, '11111111-1111-1111-1111-111111111111'::uuid, 'Thanks! The AI did a great job with the lighting', 'text', NOW() - INTERVAL '2 days' + INTERVAL '15 minutes'),
  ('m1111111-1111-0005-0000-000000000005'::uuid, 'c1111111-1111-1111-1111-111111111111'::uuid, current_user_id, 'I need to try that filter too!', 'text', NOW() - INTERVAL '1 hour');
END $$;

-- Update media_id for meme message (using first demo media)
UPDATE messages
SET media_id = '20000001-0000-0000-0000-000000000001'::uuid
WHERE id = 'm1111111-1111-0002-0000-000000000002'::uuid;

-- Chat 2 messages (with Alex)
DO $$
DECLARE
  current_user_id UUID;
BEGIN
  SELECT id INTO current_user_id FROM auth.users ORDER BY created_at LIMIT 1;

  INSERT INTO messages (id, chat_id, sender_id, content, message_type, created_at) VALUES
  ('m2222222-2222-0001-0000-000000000001'::uuid, 'c2222222-2222-2222-2222-222222222222'::uuid, '22222222-2222-2222-2222-222222222222'::uuid, 'Yo! Have you seen the new anime filter?', 'text', NOW() - INTERVAL '5 days'),
  ('m2222222-2222-0002-0000-000000000002'::uuid, 'c2222222-2222-2222-2222-222222222222'::uuid, current_user_id, 'Not yet! Is it good?', 'text', NOW() - INTERVAL '5 days' + INTERVAL '3 minutes'),
  ('m2222222-2222-0003-0000-000000000003'::uuid, 'c2222222-2222-2222-2222-222222222222'::uuid, '22222222-2222-2222-2222-222222222222'::uuid, 'It''s incredible! Here, I made this:', 'text', NOW() - INTERVAL '5 days' + INTERVAL '5 minutes'),
  ('m2222222-2222-0004-0000-000000000004'::uuid, 'c2222222-2222-2222-2222-222222222222'::uuid, '22222222-2222-2222-2222-222222222222'::uuid, NULL, 'meme', NOW() - INTERVAL '5 days' + INTERVAL '6 minutes'),
  ('m2222222-2222-0005-0000-000000000005'::uuid, 'c2222222-2222-2222-2222-222222222222'::uuid, current_user_id, 'That''s so cool! 😍', 'text', NOW() - INTERVAL '3 hours');
END $$;

UPDATE messages
SET media_id = '20000002-0000-0000-0000-000000000002'::uuid
WHERE id = 'm2222222-2222-0004-0000-000000000004'::uuid;

-- Chat 3 messages (with Maya)
DO $$
DECLARE
  current_user_id UUID;
BEGIN
  SELECT id INTO current_user_id FROM auth.users ORDER BY created_at LIMIT 1;

  INSERT INTO messages (id, chat_id, sender_id, content, message_type, created_at) VALUES
  ('m3333333-3333-0001-0000-000000000001'::uuid, 'c3333333-3333-3333-3333-333333333333'::uuid, current_user_id, 'Hey Maya! Want to collab on some memes?', 'text', NOW() - INTERVAL '1 day'),
  ('m3333333-3333-0002-0000-000000000002'::uuid, 'c3333333-3333-3333-3333-333333333333'::uuid, '33333333-3333-3333-3333-333333333333'::uuid, 'Absolutely! I''m always down for meme creation 🎨', 'text', NOW() - INTERVAL '1 day' + INTERVAL '2 minutes'),
  ('m3333333-3333-0003-0000-000000000003'::uuid, 'c3333333-3333-3333-3333-333333333333'::uuid, current_user_id, 'Perfect! Let''s use the retro 80s filter', 'text', NOW() - INTERVAL '1 day' + INTERVAL '5 minutes'),
  ('m3333333-3333-0004-0000-000000000004'::uuid, 'c3333333-3333-3333-3333-333333333333'::uuid, '33333333-3333-3333-3333-333333333333'::uuid, 'Yes! That one is trending right now 🌆', 'text', NOW() - INTERVAL '30 minutes');
END $$;

-- ============================================================
-- Success Message
-- ============================================================

DO $$
BEGIN
  RAISE NOTICE '✅ Chat demo data loaded successfully!';
  RAISE NOTICE '📊 Created:';
  RAISE NOTICE '   - 3 direct chats';
  RAISE NOTICE '   - 14 messages total';
  RAISE NOTICE '   - 2 meme messages with media';
  RAISE NOTICE '💬 Chat feature is ready to use!';
END $$;
