import 'package:flutter/foundation.dart';

class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.expiresAtUtc,
    required this.userId,
    required this.name,
    required this.email,
    required this.role,
  });

  final String accessToken;
  final DateTime expiresAtUtc;
  final String userId;
  final String name;
  final String email;
  final int role;
}

class AuthSessionStore extends ChangeNotifier {
  AuthSessionStore({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  AuthSession? _session;

  AuthSession? get currentSession {
    final session = _session;
    if (session != null && !session.expiresAtUtc.isAfter(_clock().toUtc())) {
      _session = null;
      notifyListeners();
    }
    return _session;
  }

  void establish(AuthSession session) {
    if (!session.expiresAtUtc.isAfter(_clock().toUtc())) {
      throw ArgumentError.value(session.expiresAtUtc, 'expiresAtUtc');
    }
    _session = session;
    notifyListeners();
  }

  bool clearIfCurrent(AuthSession session) {
    if (!identical(currentSession, session)) return false;
    _session = null;
    notifyListeners();
    return true;
  }

  void clear() {
    if (_session == null) return;
    _session = null;
    notifyListeners();
  }
}
