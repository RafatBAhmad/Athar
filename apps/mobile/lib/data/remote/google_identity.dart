import 'package:google_sign_in/google_sign_in.dart';

/// Asks Google who the user is. Tests replace it.
abstract class GoogleIdentity {
  /// A Google ID token for our server, or null if the user cancelled.
  Future<String?> idToken();
  Future<void> signOut();
}

class GoogleSignInIdentity implements GoogleIdentity {
  GoogleSignInIdentity(this.serverClientId);
  final String serverClientId;
  Future<void>? _ready;

  Future<void> _init() => _ready ??= GoogleSignIn.instance.initialize(serverClientId: serverClientId);

  @override
  Future<String?> idToken() async {
    await _init();
    try {
      final account = await GoogleSignIn.instance.authenticate();
      return account.authentication.idToken;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }
  }

  @override
  Future<void> signOut() async {
    await _init();
    await GoogleSignIn.instance.signOut();
  }
}
