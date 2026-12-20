import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../models/chat_session.dart';

/// Persists all chat sessions locally via SharedPreferences (JSON blobs).
class SessionStore {
  static const _key = 'opengo.sessions';
  List<ChatSession> _sessions = [];

  List<ChatSession> get sessions => List.unmodifiable(_sessions);

  Future<void> load() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_key);
    if (raw == null) return;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      _sessions = list
          .map((e) => ChatSession.fromJson(e as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    } catch (_) {
      _sessions = [];
    }
  }

  Future<void> save() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(
      _key,
      jsonEncode(_sessions.map((s) => s.toJson()).toList()),
    );
  }

  ChatSession create({String providerId = 'default'}) {
    final s = ChatSession(providerId: providerId);
    _sessions.insert(0, s);
    return s;
  }

  ChatSession? byId(String id) =>
      _sessions.where((s) => s.id == id).firstOrNull;

  Future<void> remove(String id) async {
    _sessions.removeWhere((s) => s.id == id);
    await save();
  }
}
