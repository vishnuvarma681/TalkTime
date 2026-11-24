
import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  static const String backendUrl = "http://10.0.2.2:8081/api";

  User? _user;
  String? _idToken;

  StreamSubscription<User?>? _authSubscription;

  User? get user => _user;
  String? get idToken => _idToken;
  bool get isAuthenticated => _user != null;

  AuthService() {
    _authSubscription = _auth.userChanges().listen((User? user) async {
      _user = user;

      if (user != null) {
        try {
          _idToken = await user.getIdToken();

          if (_idToken != null) {
            await syncUserWithBackend(user, _idToken!);
          }
        } catch (e) {
          debugPrint("Authentication state error: $e");
        }
      } else {
        _idToken = null;
      }

      notifyListeners();
    });
  }

  Future<UserCredential> registerWithEmailAndPassword(
      String email,
      String password,
      String displayName,
      ) async {
    final userCredential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    if (userCredential.user != null) {
      await userCredential.user!.updateDisplayName(displayName);
      await userCredential.user!.reload();
    }

    return userCredential;
  }

  Future<UserCredential> signInWithEmailAndPassword(
      String email,
      String password,
      ) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<UserCredential?> signInWithGoogle() async {
    final GoogleSignInAccount? googleUser =
    await _googleSignIn.signIn();

    if (googleUser == null) return null;

    final GoogleSignInAuthentication googleAuth =
    await googleUser.authentication;

    final AuthCredential credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    return await _auth.signInWithCredential(credential);
  }

  Future<void> syncUserWithBackend(User user, String token) async {
    try {
      final response = await http.post(
        Uri.parse("$backendUrl/auth/sync"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({
          "email": user.email ?? "",
          "displayName": user.displayName ??
              user.email?.split('@').first ??
              "User",
          "photoUrl": user.photoURL ?? "",
        }),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        debugPrint("User synced successfully with backend.");
      } else {
        debugPrint(
          "User sync failed: ${response.statusCode} - ${response.body}",
        );
      }
    } catch (e) {
      debugPrint("Backend sync error: $e");
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    await _googleSignIn.signOut();

    _user = null;
    _idToken = null;

    notifyListeners();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
