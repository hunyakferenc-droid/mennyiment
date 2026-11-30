import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'menti_life_dialogue.dart';

enum CompanionAction { arcade, woods }

class CompanionReply {
  const CompanionReply(this.text, this.action);
  final String text;
  final CompanionAction? action;
}

/// Optional transport for an app-owned backend. The app never stores a
/// provider key, a session token, or server transcripts in its preferences.
class MentiCompanionBackend {
  MentiCompanionBackend({
    required Uri origin,
    required this.client,
    required this.session,
    this.deadline = const Duration(seconds: 6),
  }) : endpoint = _validateOrigin(origin).resolve('/v1/companion/turns');

  final Uri endpoint;
  final http.Client client;
  final Future<String?> Function() session;
  final Duration deadline;

  static Uri _validateOrigin(Uri uri) {
    final loopback = ['localhost', '127.0.0.1', '::1'].contains(uri.host);
    if (uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        (uri.path.isNotEmpty && uri.path != '/') ||
        (uri.scheme != 'https' && !(loopback && uri.scheme == 'http'))) {
      throw ArgumentError(
        'A TLS backend origin or a local test origin is required',
      );
    }
    return uri;
  }

  /// Consent belongs to this one request. No journal, history or memory fits
  /// the request schema. Null signals that the caller can show a local reply.
  Future<CompanionReply?> turn({
    required bool consent,
    required String text,
    required String language,
    required LifeTone tone,
  }) async {
    final message = text.trim();
    if (!consent ||
        !const ['hu', 'en'].contains(language) ||
        message.isEmpty ||
        message.length > 480) {
      return null;
    }
    final abort = Completer<void>();
    Future<CompanionReply?> send() async {
      final token = await session();
      if (abort.isCompleted ||
          token == null ||
          !RegExp(r'^[A-Za-z0-9_.~+/=-]{1,2048}$').hasMatch(token)) {
        return null;
      }
      final request =
          http.AbortableRequest('POST', endpoint, abortTrigger: abort.future)
            ..followRedirects = false
            ..headers.addAll({
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            })
            ..body = jsonEncode({
              'v': 1,
              'language': language,
              'tone': tone.name,
              'text': message,
            });
      final response = await client.send(request);
      if (response.statusCode != 200 ||
          !((response.headers['content-type'] ?? '').split(';').first.trim() ==
              'application/json')) {
        return null;
      }
      final bytes = <int>[];
      await for (final part in response.stream) {
        if (bytes.length + part.length > 8192) return null;
        bytes.addAll(part);
      }
      final data = jsonDecode(utf8.decode(bytes));
      if (data is! Map<String, dynamic> ||
          data['v'] != 1 ||
          data['text'] is! String) {
        return null;
      }
      final reply = (data['text'] as String).trim();
      if (reply.isEmpty || reply.length > 600) return null;
      final action = CompanionAction.values
          .where((item) => item.name == data['action'])
          .firstOrNull;
      return CompanionReply(reply, action);
    }

    try {
      return await send().timeout(deadline);
    } catch (_) {
      return null;
    } finally {
      abort.complete();
    }
  }
}
