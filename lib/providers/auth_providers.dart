import 'package:flutter/foundation.dart';
import '../models/user_model.dart';

/// Simple user provider — no Firebase/Google/Facebook auth.
/// The username is hardcoded here. Change [displayName] to whatever you like.
class AuthProvider extends ChangeNotifier {
  final UserModel _user = UserModel(
    uid: 'local_user',
    displayName: 'Bivek',
    email: null,
    photoURL: null,
  );

  UserModel get userModel => _user;
  bool get isLoggedIn => true; // always "logged in"

  // No-op kept so any stray call doesn't break things.
  Future<void> signOut() async {}
}