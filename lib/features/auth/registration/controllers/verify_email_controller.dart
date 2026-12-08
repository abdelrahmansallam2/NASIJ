import 'dart:async';

import 'package:flutter/foundation.dart';

typedef VerifyEmailRequest = Future<bool> Function(String code);
typedef ResendCodeRequest = Future<bool> Function();

class VerifyEmailController extends ChangeNotifier {
  VerifyEmailController({
    this.verifyRequest,
    this.resendRequest,
    this.onVerified,
    this.resendSeconds = 45,
  }) {
    _startCountdown();
  }

  static const int codeLength = 6;

  final VerifyEmailRequest? verifyRequest;
  final ResendCodeRequest? resendRequest;
  final ValueChanged<String>? onVerified;
  final int resendSeconds;

  final List<String> _digits = List<String>.filled(codeLength, '');
  int _remainingSeconds = 0;
  bool _submitting = false;
  bool _resending = false;
  bool _disposed = false;
  Timer? _resendTimer;

  String get code => _digits.join();
  int get remainingSeconds => _remainingSeconds;
  bool get isSubmitting => _submitting;
  bool get isResending => _resending;
  bool get isCodeComplete => _digits.every((d) => d.isNotEmpty);
  bool get canResend => _remainingSeconds <= 0 && !_resending;

  String digitAt(int index) => _digits[index];

  int get firstEmptyIndex => _digits.indexWhere((d) => d.isEmpty);

  int setDigit(int index, String value) {
    if (_disposed || index < 0 || index >= codeLength) return index;
    final digits = _digitsOnly(value);
    if (digits.isEmpty) {
      _digits[index] = '';
      _notify();
      return index;
    }
    if (digits.length > 1) {
      applyCode(digits);
      return firstEmptyIndex == -1 ? codeLength - 1 : firstEmptyIndex;
    }
    _digits[index] = digits;
    _notify();
    return index < codeLength - 1 ? index + 1 : codeLength - 1;
  }

  int applyCode(String value) {
    if (_disposed) return 0;
    final digits = _digitsOnly(value);
    if (digits.isEmpty) return firstEmptyIndex == -1 ? 0 : firstEmptyIndex;
    final count = digits.length < codeLength ? digits.length : codeLength;
    for (var i = 0; i < count; i++) {
      _digits[i] = digits[i];
    }
    _notify();
    return count < codeLength ? count : codeLength - 1;
  }

  int deleteBackward(int index) {
    if (_disposed || index < 0 || index >= codeLength) return index;
    if (_digits[index].isNotEmpty) {
      _digits[index] = '';
    } else if (index > 0) {
      _digits[index - 1] = '';
      index -= 1;
    }
    _notify();
    return index;
  }

  void clearDigits() {
    if (_disposed) return;
    for (var i = 0; i < codeLength; i++) {
      _digits[i] = '';
    }
    _notify();
  }

  Future<void> verify() async {
    if (_disposed || _submitting || !isCodeComplete) return;
    _submitting = true;
    _notify();
    try {
      final request = verifyRequest;
      if (request != null) {
        // TODO(api): replace the injected request with the real verification endpoint.
        final success = await request(code);
        if (success && !_disposed) onVerified?.call(code);
      } else {
        // TODO(api): temporary mock success until Frame 11 has an approved flow.
        if (!_disposed) onVerified?.call(code);
      }
    } finally {
      if (!_disposed) {
        _submitting = false;
        _notify();
      }
    }
  }

  Future<void> resend() async {
    if (_disposed || _resending || !canResend) return;
    _resending = true;
    _notify();
    try {
      final request = resendRequest;
      var success = true;
      if (request != null) {
        // TODO(api): replace the injected request with the real resend endpoint.
        success = await request();
      } else {
        // TODO(api): temporary mock resend; no "code sent" message in static phase.
      }
      if (!_disposed && success) {
        clearDigits();
        _startCountdown();
      }
    } finally {
      if (!_disposed) {
        _resending = false;
        _notify();
      }
    }
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _resendTimer?.cancel();
    _resendTimer = null;
    super.dispose();
  }

  void _startCountdown() {
    _resendTimer?.cancel();
    _remainingSeconds = resendSeconds;
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_disposed) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds <= 1) {
        _remainingSeconds = 0;
        timer.cancel();
        _resendTimer = null;
        _notify();
        return;
      }
      _remainingSeconds -= 1;
      _notify();
    });
    _notify();
  }

  String _digitsOnly(String value) => value.replaceAll(RegExp(r'\D'), '');

  void _notify() {
    if (!_disposed) notifyListeners();
  }
}
