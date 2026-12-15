import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasij/features/auth/registration/controllers/verify_email_controller.dart';

void main() {
  test('digits, paste and backspace keep the six-box code in sync', () {
    final controller = VerifyEmailController();
    addTearDown(controller.dispose);

    expect(controller.setDigit(0, '1'), 1);
    expect(controller.setDigit(1, 'x'), 1);
    expect(controller.digitAt(1), '');
    expect(controller.setDigit(1, '2'), 2);

    expect(controller.applyCode('345678'), 5);
    expect(controller.code, '345678');
    expect(controller.isCodeComplete, isTrue);

    expect(controller.deleteBackward(5), 5);
    expect(controller.code, '34567');
    expect(controller.deleteBackward(5), 4);
    expect(controller.code, '3456');
    expect(controller.deleteBackward(0), 0);
    expect(controller.code, '456');
  });

  test('verify uses a complete code and blocks repeated submissions', () async {
    final verified = <String>[];
    final request = Completer<bool>();
    final controller = VerifyEmailController(
      onVerified: verified.add,
      verifyRequest: (_) => request.future,
    );
    addTearDown(controller.dispose);

    await controller.verify();
    expect(verified, isEmpty);

    controller.applyCode('123456');
    final first = controller.verify();
    final second = controller.verify();
    request.complete(true);
    await Future.wait([first, second]);
    expect(verified, ['123456']);
  });

  test('resend restarts countdown only after a successful request', () {
    fakeAsync((async) {
      var calls = 0;
      var shouldSucceed = false;
      final controller = VerifyEmailController(
        resendSeconds: 45,
        resendRequest: () async {
          calls += 1;
          return shouldSucceed;
        },
      );

      expect(controller.canResend, isFalse);
      controller.applyCode('123456');
      async.elapse(const Duration(seconds: 45));
      expect(controller.canResend, isTrue);

      controller.resend();
      async.flushMicrotasks();
      expect(calls, 1);
      expect(controller.remainingSeconds, 0);
      expect(controller.code, '123456');

      shouldSucceed = true;
      controller.resend();
      async.flushMicrotasks();
      expect(calls, 2);
      expect(controller.remainingSeconds, 45);
      expect(controller.code, '');
      expect(controller.canResend, isFalse);

      controller.dispose();
    });
  });

  test('dispose cancels the resend timer', () {
    fakeAsync((async) {
      final controller = VerifyEmailController(resendSeconds: 45);
      expect(controller.remainingSeconds, 45);

      async.elapse(const Duration(seconds: 2));
      expect(controller.remainingSeconds, 43);

      controller.dispose();
      async.elapse(const Duration(seconds: 10));
      expect(controller.remainingSeconds, 43);
    });
  });
}
