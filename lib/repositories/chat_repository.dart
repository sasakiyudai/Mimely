import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/chat.dart';
import '../models/message.dart';
import '../models/user_profile.dart';

class ChatRepository {
  final SupabaseClient _supabase;

  ChatRepository(this._supabase);

  // Get all chats for current user
  Future<List<Chat>> getChats() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('Not authenticated');

    // Get chat IDs where user is a member
    final memberResponse = await _supabase
        .from('chat_members')
        .select('chat_id')
        .eq('user_id', userId);

    final chatIds = (memberResponse as List).map((m) => m['chat_id']).toList();

    if (chatIds.isEmpty) return [];

    // Get chats with messages
    final response = await _supabase
        .from('chats')
        .select('*')
        .inFilter('id', chatIds)
        .order('updated_at', ascending: false);

    // For each chat, get the last message
    final chats = <Chat>[];
    for (final chatData in response as List) {
      final chatId = chatData['id'];

      // Get last message
      final messagesResponse = await _supabase
          .from('messages')
          .select('content, created_at, message_type')
          .eq('chat_id', chatId)
          .order('created_at', ascending: false)
          .limit(1);

      String? lastMessage;
      DateTime? lastMessageAt;

      if ((messagesResponse as List).isNotEmpty) {
        final lastMsg = messagesResponse.first;
        lastMessage = lastMsg['message_type'] == 'text'
            ? lastMsg['content']
            : lastMsg['message_type'] == 'meme' ? '📸 Sent a meme' : '🖼️ Sent an image';
        lastMessageAt = DateTime.parse(lastMsg['created_at']);
      }

      final chat = Chat.fromJson(chatData);
      chats.add(chat.copyWith(
        lastMessage: lastMessage,
        lastMessageAt: lastMessageAt,
      ));
    }

    return chats;
  }

  // Get messages for a specific chat
  Future<List<Message>> getMessages(String chatId) async {
    final response = await _supabase
        .from('messages')
        .select('''
          *,
          sender:profiles!sender_id(*),
          media:generated_media(*)
        ''')
        .eq('chat_id', chatId)
        .order('created_at', ascending: true);

    return (response as List).map((msgData) {
      final message = Message.fromJson(msgData);

      // Parse relations
      UserProfile? sender;
      if (msgData['sender'] != null) {
        sender = UserProfile.fromJson(msgData['sender']);
      }

      return message.copyWith(sender: sender);
    }).toList();
  }

  // Send text message
  Future<Message> sendMessage({
    required String chatId,
    required String content,
  }) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('Not authenticated');

    final response = await _supabase
        .from('messages')
        .insert({
          'chat_id': chatId,
          'sender_id': userId,
          'content': content,
          'message_type': 'text',
        })
        .select()
        .single();

    return Message.fromJson(response);
  }

  // Send meme message
  Future<Message> sendMeme({
    required String chatId,
    required String mediaId,
  }) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('Not authenticated');

    final response = await _supabase
        .from('messages')
        .insert({
          'chat_id': chatId,
          'sender_id': userId,
          'media_id': mediaId,
          'message_type': 'meme',
        })
        .select()
        .single();

    return Message.fromJson(response);
  }

  // Update last read time
  Future<void> updateLastRead(String chatId) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('Not authenticated');

    await _supabase
        .from('chat_members')
        .update({'last_read_at': DateTime.now().toIso8601String()})
        .eq('chat_id', chatId)
        .eq('user_id', userId);
  }

  // Get or create direct chat with another user
  Future<Chat> getOrCreateDirectChat(String otherUserId) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('Not authenticated');

    // Try to find existing chat
    final existingChats = await _supabase
        .from('chats')
        .select('''
          *,
          chat_members!inner(user_id)
        ''')
        .eq('type', 'direct')
        .eq('chat_members.user_id', userId);

    // Check if chat with this user already exists
    for (final chatData in existingChats as List) {
      final members = await _supabase
          .from('chat_members')
          .select('user_id')
          .eq('chat_id', chatData['id']);

      final memberIds = (members as List).map((m) => m['user_id']).toSet();
      if (memberIds.contains(otherUserId) && memberIds.length == 2) {
        return Chat.fromJson(chatData);
      }
    }

    // Create new chat
    final chatResponse = await _supabase
        .from('chats')
        .insert({'type': 'direct'})
        .select()
        .single();

    // Add members
    await _supabase.from('chat_members').insert([
      {'chat_id': chatResponse['id'], 'user_id': userId},
      {'chat_id': chatResponse['id'], 'user_id': otherUserId},
    ]);

    return Chat.fromJson(chatResponse);
  }
}
