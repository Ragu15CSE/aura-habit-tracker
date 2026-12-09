import 'dart:math';

class OtpSession {
  final String code;
  final DateTime expiresAt;
  final DateTime sentAt;
  int attemptsRemaining;

  OtpSession({
    required this.code,
    required this.expiresAt,
    required this.sentAt,
    this.attemptsRemaining = 5,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}

enum OtpVerifyStatus {
  success,
  invalidCode,
  expired,
  maxAttemptsExceeded,
  noSessionFound,
}

class OtpVerifyResult {
  final OtpVerifyStatus status;
  final String message;

  OtpVerifyResult({required this.status, required this.message});

  bool get isSuccess => status == OtpVerifyStatus.success;
}

class OtpService {
  static final Map<String, OtpSession> _sessions = {};
  static const int otpValidityMinutes = 5;
  static const int resendCooldownSeconds = 60;

  static String _formatEmail(String email) => email.trim().toLowerCase();

  /// Generates and sends a 6-digit OTP to the specified email.
  static Future<Map<String, dynamic>> generateAndSendOtp({
    required String email,
  }) async {
    final key = _formatEmail(email);
    final now = DateTime.now();

    // Check resend cooldown
    if (_sessions.containsKey(key)) {
      final session = _sessions[key]!;
      final elapsed = now.difference(session.sentAt).inSeconds;
      if (elapsed < resendCooldownSeconds) {
        final remainingSeconds = resendCooldownSeconds - elapsed;
        return {
          'success': false,
          'cooldownRemaining': remainingSeconds,
          'message': 'Please wait $remainingSeconds seconds before requesting a new code.',
          'code': session.code,
        };
      }
    }

    // Generate random 6-digit number between 100000 and 999999
    final random = Random.secure();
    final otpCode = (100000 + random.nextInt(900000)).toString();

    final newSession = OtpSession(
      code: otpCode,
      expiresAt: now.add(const Duration(minutes: otpValidityMinutes)),
      sentAt: now,
      attemptsRemaining: 5,
    );

    _sessions[key] = newSession;

    // Simulated email delivery hook (In production, dispatch via Cloud Function / SMTP / Firebase Extensions)
    // ignore: avoid_print
    print('📧 [Aura OTP Engine] Verification code for $email: $otpCode (Valid for $otpValidityMinutes minutes)');

    return {
      'success': true,
      'code': otpCode,
      'message': 'A 6-digit verification code has been dispatched to $email.',
    };
  }

  /// Verifies a user-provided 6-digit OTP.
  static OtpVerifyResult verifyOtp({
    required String email,
    required String inputOtp,
  }) {
    final key = _formatEmail(email);
    final cleanInput = inputOtp.trim();

    if (!_sessions.containsKey(key)) {
      return OtpVerifyResult(
        status: OtpVerifyStatus.noSessionFound,
        message: 'No active OTP request found. Please request a new code.',
      );
    }

    final session = _sessions[key]!;

    if (session.isExpired) {
      _sessions.remove(key);
      return OtpVerifyResult(
        status: OtpVerifyStatus.expired,
        message: 'This verification code has expired. Please request a new one.',
      );
    }

    if (session.attemptsRemaining <= 0) {
      _sessions.remove(key);
      return OtpVerifyResult(
        status: OtpVerifyStatus.maxAttemptsExceeded,
        message: 'Maximum verification attempts exceeded. Please request a new code.',
      );
    }

    if (session.code != cleanInput) {
      session.attemptsRemaining -= 1;
      return OtpVerifyResult(
        status: OtpVerifyStatus.invalidCode,
        message: 'Incorrect code. ${session.attemptsRemaining} attempts remaining.',
      );
    }

    // OTP matched successfully -> cleanup
    _sessions.remove(key);
    return OtpVerifyResult(
      status: OtpVerifyStatus.success,
      message: 'Email successfully verified!',
    );
  }

  /// Gets remaining cooldown seconds for resending OTP
  static int getRemainingCooldownSeconds(String email) {
    final key = _formatEmail(email);
    if (!_sessions.containsKey(key)) return 0;
    final elapsed = DateTime.now().difference(_sessions[key]!.sentAt).inSeconds;
    return max(0, resendCooldownSeconds - elapsed);
  }

  /// Retrieves the active code for development preview
  static String? getActiveOtpCode(String email) {
    final key = _formatEmail(email);
    if (!_sessions.containsKey(key)) return null;
    final session = _sessions[key]!;
    if (session.isExpired) return null;
    return session.code;
  }

  /// Clears active OTP session
  static void clearSession(String email) {
    _sessions.remove(_formatEmail(email));
  }
}
