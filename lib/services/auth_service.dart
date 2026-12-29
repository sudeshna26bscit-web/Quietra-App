import 'dart:convert';
import 'dart:math';

enum AuthErrorType {
  invalidCredentials,
  emailAlreadyExists,
  accountLocked,
  weakPassword,
}

class AuthResult {
  const AuthResult._({
    required this.success,
    this.fullName,
    this.email,
    this.phone,
    this.errorType,
    this.message,
  });

  factory AuthResult.ok({
    required String fullName,
    required String email,
    required String phone,
  }) =>
      AuthResult._(
        success: true,
        fullName: fullName,
        email: email,
        phone: phone,
      );

  factory AuthResult.fail(AuthErrorType type, String message) => AuthResult._(
        success: false,
        errorType: type,
        message: message,
      );

  final bool success;
  final String? fullName;
  final String? email;
  final String? phone;
  final AuthErrorType? errorType;
  final String? message;
}

/// Local authentication service with salted password derivation and
/// brute-force lockout protection.
///
/// Replace the in-memory [_accounts] map with your production auth backend
/// (e.g. Firebase Auth, Supabase, or an HTTPS API) before releasing.
class SecureAuthService {
  SecureAuthService() {
    // Demo resident account so login can be tested immediately.
    register(
      fullName: 'Maya Patel',
      email: 'resident@quietra.app',
      phone: '+1 (555) 234-5678',
      password: 'Quiet@2026',
    );
  }

  static const int maxFailedAttempts = 5;
  static const Duration lockoutDuration = Duration(seconds: 30);

  final Map<String, _StoredAccount> _accounts = {};
  final Map<String, int> _failedAttempts = {};
  final Map<String, DateTime> _lockedUntil = {};
  final Random _random = Random.secure();

  AuthResult register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) {
    final normalizedEmail = email.trim().toLowerCase();
    if (_accounts.containsKey(normalizedEmail)) {
      return AuthResult.fail(
        AuthErrorType.emailAlreadyExists,
        'An account with this email already exists. Try signing in instead.',
      );
    }

    final salt = _generateSalt();
    final derivedHash = _deriveDigest(password, salt);
    _accounts[normalizedEmail] = _StoredAccount(
      fullName: fullName.trim(),
      email: normalizedEmail,
      phone: phone.trim(),
      salt: salt,
      passwordHash: derivedHash,
    );

    return AuthResult.ok(
      fullName: fullName.trim(),
      email: normalizedEmail,
      phone: phone.trim(),
    );
  }

  AuthResult signIn({
    required String email,
    required String password,
  }) {
    final normalizedEmail = email.trim().toLowerCase();

    final lockExpiry = _lockedUntil[normalizedEmail];
    if (lockExpiry != null && DateTime.now().isBefore(lockExpiry)) {
      final remaining = lockExpiry.difference(DateTime.now()).inSeconds + 1;
      return AuthResult.fail(
        AuthErrorType.accountLocked,
        'Too many attempts. Please wait ${remaining}s and try again.',
      );
    }

    final account = _accounts[normalizedEmail];
    if (account == null) {
      _recordFailure(normalizedEmail);
      return AuthResult.fail(
        AuthErrorType.invalidCredentials,
        'Incorrect email or password.',
      );
    }

    final candidateHash = _deriveDigest(password, account.salt);
    if (!_constantTimeEquals(candidateHash, account.passwordHash)) {
      final remaining = _recordFailure(normalizedEmail);
      if (remaining == 0) {
        return AuthResult.fail(
          AuthErrorType.accountLocked,
          'Account temporarily locked for ${lockoutDuration.inSeconds}s due to multiple failed attempts.',
        );
      }
      return AuthResult.fail(
        AuthErrorType.invalidCredentials,
        'Incorrect email or password. $remaining attempt${remaining == 1 ? '' : 's'} remaining.',
      );
    }

    _failedAttempts.remove(normalizedEmail);
    _lockedUntil.remove(normalizedEmail);
    return AuthResult.ok(
      fullName: account.fullName,
      email: account.email,
      phone: account.phone,
    );
  }

  bool requestPasswordReset(String email) {
    final normalizedEmail = email.trim().toLowerCase();
    // Always return true to avoid leaking which emails are registered.
    return normalizedEmail.isNotEmpty;
  }

  int _recordFailure(String email) {
    final count = (_failedAttempts[email] ?? 0) + 1;
    if (count >= maxFailedAttempts) {
      _lockedUntil[email] = DateTime.now().add(lockoutDuration);
      _failedAttempts[email] = 0;
      return 0;
    }
    _failedAttempts[email] = count;
    return maxFailedAttempts - count;
  }

  String _generateSalt() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    return base64Url.encode(bytes);
  }

  // Lightweight pure-Dart iterated mixing digest (for local stub only).
  String _deriveDigest(String password, String salt) {
    var bytes = utf8.encode('$salt::$password');
    final state = List<int>.filled(32, 0x5A);
    for (var round = 0; round < 64; round++) {
      for (var i = 0; i < bytes.length; i++) {
        final idx = (i + round) % state.length;
        state[idx] = ((state[idx] ^ bytes[i]) + (idx * 31) + round) & 0xFF;
      }
      bytes = List<int>.from(state);
    }
    return base64Url.encode(state);
  }

  bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}

class _StoredAccount {
  const _StoredAccount({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.salt,
    required this.passwordHash,
  });

  final String fullName;
  final String email;
  final String phone;
  final String salt;
  final String passwordHash;
}
