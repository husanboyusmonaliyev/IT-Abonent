import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class TelegramSendResult {
  final bool success;
  final String message;

  const TelegramSendResult({required this.success, required this.message});
}

class AppSettingsService {
  static const _keyBotToken = 'tg_bot_token';
  static const _keyChatId = 'tg_chat_id';
  static const _keyIsAdmin = 'role_is_admin';
  static const _keyActiveOrgId = 'active_org_id';

  Future<({String token, String chatId})> getTelegramConfig() async {
    final prefs = await SharedPreferences.getInstance();
    return (
      token: prefs.getString(_keyBotToken) ?? '',
      chatId: prefs.getString(_keyChatId) ?? '',
    );
  }

  Future<void> saveTelegramConfig(String token, String chatId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyBotToken, token.trim());
    await prefs.setString(_keyChatId, chatId.trim());
  }

  Future<bool> isAdminMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsAdmin) ?? false;
  }

  Future<void> setAdminMode(bool isAdmin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsAdmin, isAdmin);
  }

  Future<int> getActiveOrgId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyActiveOrgId) ?? 1;
  }

  Future<void> setActiveOrgId(int orgId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyActiveOrgId, orgId);
  }

  Future<TelegramSendResult> testBotConnection(String token) async {
    final clean = token.trim();
    if (clean.isEmpty) {
      return const TelegramSendResult(
        success: false,
        message: 'Bot token kiritilmagan',
      );
    }
    try {
      final uri = Uri.parse('https://api.telegram.org/bot$clean/getMe');
      final res = await http.get(uri).timeout(const Duration(seconds: 8));
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      if (res.statusCode == 200 && body['ok'] == true) {
        final username = (body['result'] as Map<String, dynamic>)['username'];
        return TelegramSendResult(
          success: true,
          message: 'Ulandi: @$username',
        );
      }
      return TelegramSendResult(
        success: false,
        message: 'Telegram xatosi: ${body['description'] ?? res.statusCode}',
      );
    } catch (e) {
      return TelegramSendResult(
        success: false,
        message: 'Tarmoq xatosi: $e',
      );
    }
  }

  Future<TelegramSendResult> sendTicketNotification({
    required String orgName,
    required String category,
    required String urgency,
    required String deviceName,
    required String description,
  }) async {
    final cfg = await getTelegramConfig();
    if (cfg.token.isEmpty || cfg.chatId.isEmpty) {
      return const TelegramSendResult(
        success: false,
        message: 'Telegram-bot sozlanmagan (faqat lokal bazaga saqlandi)',
      );
    }

    final text = '''
🛠 *IT-Abonent: Yangi texnik ariza*
🏢 Tashkilot: $orgName
📌 Toifa: $category
⚡ Muhimlik: $urgency
💻 Texnika: $deviceName
📝 Tavsif: $description
⏱ SLA: 15 daqiqa ichida masofaviy javob
''';

    try {
      final uri = Uri.parse(
        'https://api.telegram.org/bot${cfg.token}/sendMessage',
      );
      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'chat_id': cfg.chatId,
              'text': text,
              'parse_mode': 'Markdown',
            }),
          )
          .timeout(const Duration(seconds: 8));

      final body = jsonDecode(res.body) as Map<String, dynamic>;
      if (res.statusCode == 200 && body['ok'] == true) {
        return const TelegramSendResult(
          success: true,
          message: 'Ariza SQLite va Telegram-botga yuborildi',
        );
      }
      return TelegramSendResult(
        success: false,
        message: 'SQLite ga saqlandi, Telegram xatosi: ${body['description']}',
      );
    } catch (e) {
      return TelegramSendResult(
        success: false,
        message: 'SQLite ga saqlandi, Telegram oflayn: $e',
      );
    }
  }
}
