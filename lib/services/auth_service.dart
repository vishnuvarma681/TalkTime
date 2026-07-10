import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  static const String backendUrl = "http://10.0.2.2:8080/api";

  User? _user;
  String? _idToken;

  User? get user => _user;
  String? get idToken => _idToken;
  bool get isAuthenticated => _user != null;

  AuthService() {
    _auth.authStateChanges().listen((User? user) async {
      _user = user;
      if (user != null) {
        _idToken = await user.getIdToken();
        await syncUserWithBackend();
      } else {
        _idToken = null;
      }
      notifyListeners();
    });
  }

  Future<UserCredential> registerWithEmailAndPassword(
      String email, String password, String displayName) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (userCredential.user != null) {
        await userCredential.user!.updateDisplayName(displayName);
        _user = _auth.currentUser;
        _idToken = await _user!.getIdToken();
        await syncUserWithBackend();
        notifyListeners();
      }
      return userCredential;
    } catch (e) {
      rethrow;
    }
  }

  Future<UserCredential> signInWithEmailAndPassword(
      String email, String password) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      _user = userCredential.user;
      if (_user != null) {
        _idToken = await _user!.getIdToken();
        await syncUserWithBackend();
        notifyListeners();
      }
      return userCredential;
    } catch (e) {
      rethrow;
    }
  }

  Future<UserCredential?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      UserCredential userCredential = await _auth.signInWithCredential(credential);
      _user = userCredential.user;
      if (_user != null) {
        _idToken = await _user!.getIdToken();
        await syncUserWithBackend();
        notifyListeners();
      }
      return userCredential;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> syncUserWithBackend() async {
    if (_idToken == null || _user == null) return;

    try {
      final response = await http.post(
        Uri.parse("$backendUrl/auth/sync"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $_idToken",
        },
        body: jsonEncode({
          "email": _user!.email ?? "",
          "displayName": _user!.displayName ?? _user!.email!.split('@')[0],
          "photoUrl": _user!.photoURL ?? "",
        }),
      );

      if (response.statusCode == 200) {
        debugPrint("User synced successfully with Spring Boot backend.");
      } else {
        debugPrint("Failed to sync user: ${response.statusCode} - ${response.body}");
      }
    } catch (e) {
      debugPrint("Error syncing user with backend: $e");
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    await _googleSignIn.signOut();
    _user = null;
    _idToken = null;
    notifyListeners();
  }
}
