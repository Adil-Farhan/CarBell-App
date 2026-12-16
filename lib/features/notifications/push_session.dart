import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../auth/data/auth_api_client.dart';

class PushSession {
  PushSession(this.api, this.onRequest);

  final AuthApiClient api;
  final void Function(bool opened) onRequest;
  final _subscriptions = <StreamSubscription<dynamic>>[];
  static const _storage = FlutterSecureStorage();
  static const _key = 'push.installation';
  FirebaseMessaging? _messaging;
  bool _disposed = false;
  bool _busy = false;
  bool _pending = false;
  String? _registered;
  Timer? _retry;

  Future<void> start() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await Firebase.initializeApp();
      if (_disposed) return;
      final messaging = _messaging = FirebaseMessaging.instance;
      _subscriptions.add(
        FirebaseMessaging.onMessage.listen((m) => _receive(m, false)),
      );
      _subscriptions.add(
        FirebaseMessaging.onMessageOpenedApp.listen((m) => _receive(m, true)),
      );
      _subscriptions.add(
        // The CarBell HTTP v1 sender targets registration tokens, not FIDs.
        // ignore: deprecated_member_use
        messaging.onTokenRefresh.listen(
          (_) => sync(),
          onError: (Object _) => _schedule(),
        ),
      );
      final initial = await messaging.getInitialMessage();
      if (initial != null) _receive(initial, true);
      if (_disposed) return;
      await messaging.requestPermission();
      await sync();
    } catch (_) {
      debugPrint('CarBell push initialization unavailable');
      _schedule();
    }
  }

  void _receive(RemoteMessage message, bool opened) {
    if (!_disposed && message.data['type'] == 'contact_request') {
      onRequest(opened);
    }
  }

  void _schedule() {
    if (!_disposed) {
      _retry ??= Timer(const Duration(minutes: 1), () {
        _retry = null;
        if (_messaging == null) {
          start();
        } else {
          sync();
        }
      });
    }
  }

  Future<void> sync() async {
    final messaging = _messaging;
    if (_disposed || messaging == null) return;
    if (_busy) {
      _pending = true;
      return;
    }
    _busy = true;
    try {
      final settings = await messaging.getNotificationSettings();
      if (_disposed) return;
      if (settings.authorizationStatus != AuthorizationStatus.authorized) {
        _registered = null;
        if (settings.authorizationStatus == AuthorizationStatus.denied) {
          final id = await _storage.read(key: _key);
          if (!_disposed && id != null) await api.delete('/api/v1/devices/$id');
        }
        return;
      }
      // Keep this aligned with the token-based device API.
      // ignore: deprecated_member_use
      final token = await messaging.getToken();
      if (token == null) {
        _schedule();
        return;
      }
      if (_disposed || token == _registered) return;
      var id = await _storage.read(key: _key);
      if (id == null) {
        final random = Random.secure();
        id = base64Url.encode(List.generate(24, (_) => random.nextInt(256)));
        await _storage.write(key: _key, value: id);
      }
      if (_disposed) return;
      await api.putJson(
        '/api/v1/devices/$id',
        data: {'platform': 'android', 'fcmToken': token},
      );
      _registered = token;
      _retry?.cancel();
      _retry = null;
      if (kDebugMode) debugPrint('CarBell push registered');
    } catch (_) {
      debugPrint('CarBell push registration will retry');
      _schedule();
    } finally {
      _busy = false;
      if (_pending) {
        _pending = false;
        unawaited(sync());
      }
    }
  }

  void dispose() {
    _disposed = true;
    _retry?.cancel();
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
  }
}
