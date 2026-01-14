import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  static const List<String> _scopes = <String>[
    'https://www.googleapis.com/auth/cloud-platform',
  ];

  // No google_sign_in 6.x você instancia assim:
  final GoogleSignIn _google = GoogleSignIn(scopes: _scopes);

  GoogleSignInAccount? _user;

  Future<void> init() async {
    // tenta recuperar login anterior (silencioso)
    _user = await _google.signInSilently();
  }

  GoogleSignInAccount? get currentUser => _user;

  Future<GoogleSignInAccount> signIn() async {
    final user = await _google.signIn();
    if (user == null) {
      throw Exception('Login cancelado.');
    }
    _user = user;
    return user;
  }

  Future<void> signOut() async {
    await _google.signOut();
    _user = null;
  }

  Future<String> getAccessTokenOrThrow() async {
    _user ??= await _google.signInSilently();
    _user ??= await signIn();

    // Em 6.x: token vem de authentication
    final auth = await _user!.authentication;
    final token = auth.accessToken;

    if (token == null || token.isEmpty) {
      throw Exception(
        'Não foi possível obter accessToken. Verifique OAuth Client (Android), consent screen e SHA-1.',
      );
    }
    return token;
  }
}
