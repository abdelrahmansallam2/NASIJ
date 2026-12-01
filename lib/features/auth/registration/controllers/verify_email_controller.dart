import 'package:nasij/features/auth/controllers/otp_code_controller.dart';

export 'package:nasij/features/auth/controllers/otp_code_controller.dart'
    show ResendCodeRequest, VerifyEmailRequest;

class VerifyEmailController extends OtpCodeController {
  VerifyEmailController({
    super.verifyRequest,
    super.resendRequest,
    super.onVerified,
    super.resendSeconds = 45,
  });

  static const int codeLength = OtpCodeController.codeLength;
}
