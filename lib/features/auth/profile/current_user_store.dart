import 'dart:async';

import 'package:flutter/foundation.dart';

import '../session/auth_session.dart';
import 'current_user.dart';
import 'current_user_api_client.dart';

enum CurrentUserLoadStatus { signedOut, loading, loaded, failed }

class CurrentUserStore extends ChangeNotifier {
  CurrentUserStore({required this.authSessionStore, required this.apiClient}) {
    authSessionStore.addListener(_handleSessionChanged);
    _synchronizeSession();
  }

  final AuthSessionStore authSessionStore;
  final CurrentUserApiClient apiClient;

  AuthSession? _requestedSession;
  CurrentUser? _currentUser;
  CurrentUserFailureKind? _failureKind;
  CurrentUserLoadStatus _status = CurrentUserLoadStatus.signedOut;
  int _requestGeneration = 0;
  bool _disposed = false;

  CurrentUser? get currentUser {
    _synchronizeSession();
    return _currentUser;
  }

  CurrentUserLoadStatus get status {
    _synchronizeSession();
    return _status;
  }

  CurrentUserFailureKind? get failureKind {
    _synchronizeSession();
    return _failureKind;
  }

  Future<void> retry() async {
    final session = authSessionStore.currentSession;
    if (session == null) {
      _synchronizeSession();
      return;
    }
    _synchronizeSession();
    if (!identical(_requestedSession, session) ||
        _status != CurrentUserLoadStatus.failed) {
      return;
    }
    _failureKind = null;
    _status = CurrentUserLoadStatus.loading;
    final generation = ++_requestGeneration;
    notifyListeners();
    await _load(session, generation);
  }

  void _handleSessionChanged() => _synchronizeSession();

  void _synchronizeSession() {
    if (_disposed) return;
    final session = authSessionStore.currentSession;
    if (identical(session, _requestedSession)) return;

    _requestedSession = session;
    _currentUser = null;
    _failureKind = null;
    final generation = ++_requestGeneration;
    if (session == null) {
      _status = CurrentUserLoadStatus.signedOut;
      notifyListeners();
      return;
    }

    _status = CurrentUserLoadStatus.loading;
    notifyListeners();
    unawaited(_load(session, generation));
  }

  Future<void> _load(AuthSession session, int generation) async {
    try {
      final currentUser = await apiClient.getCurrentUser(session);
      if (!_isRequestCurrent(session, generation)) return;
      if (currentUser.id != session.userId) {
        _setFailure(session, generation, CurrentUserFailureKind.unreadable);
        return;
      }
      _currentUser = currentUser;
      _failureKind = null;
      _status = CurrentUserLoadStatus.loaded;
      notifyListeners();
    } on CurrentUserApiException catch (error) {
      if (!_isRequestCurrent(session, generation)) return;
      if (error.kind == CurrentUserFailureKind.unauthorized) {
        authSessionStore.clearIfCurrent(session);
        return;
      }
      _setFailure(session, generation, error.kind);
    } catch (_) {
      if (!_isRequestCurrent(session, generation)) return;
      _setFailure(session, generation, CurrentUserFailureKind.network);
    }
  }

  bool _isRequestCurrent(AuthSession session, int generation) {
    return !_disposed &&
        generation == _requestGeneration &&
        identical(_requestedSession, session) &&
        identical(authSessionStore.currentSession, session);
  }

  void _setFailure(
    AuthSession session,
    int generation,
    CurrentUserFailureKind kind,
  ) {
    if (!_isRequestCurrent(session, generation)) return;
    _currentUser = null;
    _failureKind = kind;
    _status = CurrentUserLoadStatus.failed;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _requestGeneration++;
    authSessionStore.removeListener(_handleSessionChanged);
    super.dispose();
  }
}
