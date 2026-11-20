import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'consent_service.dart';

/// Production-ready Firebase Authentication Service for Kinekt.
/// Handles:
/// - Anonymous Guest Sign-In (Instant onboarding, DPDP Act 2026 compliant)
/// - Email & Password Authentication (dilip.dhara74@gmail.com / user accounts)
/// - Native Google Sign-In with Play Services & OAuth
/// - Account upgrading (converting anonymous session to authenticated account)
/// - Seamless fallback when running offline or in unit-test harnesses.
class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  static const String _serverClientId =
      '356142525004-3o275oao5m6drurv1ma767tejh47bv3a.apps.googleusercontent.com';

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    serverClientId: _serverClientId,
    scopes: ['email', 'profile'],
  );

  FirebaseAuth? _auth;
  String? _cachedLocalUid;
  bool _initialized = false;

  FirebaseAuth get auth {
    _auth ??= FirebaseAuth.instance;
    return _auth!;
  }

  bool get isFirebaseAvailable {
    try {
      return FirebaseAuth.instance.app.name.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      final consentService = ConsentService();
      _cachedLocalUid = await consentService.getOrCreateUserId();
      _initialized = true;

      // Check current user or auto-login anonymously if no session exists
      if (isFirebaseAvailable) {
        if (auth.currentUser == null) {
          try {
            await auth.signInAnonymously();
            debugPrint('[AuthService] Signed in anonymously with UID: ${auth.currentUser?.uid}');
          } catch (e) {
            debugPrint('[AuthService] Anonymous sign-in deferred: $e');
          }
        }
      }
    } catch (e) {
      debugPrint('[AuthService] Initialization notice: $e');
    }
  }

  Stream<User?> get authStateChanges {
    try {
      if (isFirebaseAvailable) {
        return auth.authStateChanges();
      }
    } catch (_) {}
    return const Stream.empty();
  }

  User? get currentUser {
    try {
      if (isFirebaseAvailable) {
        return auth.currentUser;
      }
    } catch (_) {}
    return null;
  }

  String get currentUserId {
    try {
      final uid = currentUser?.uid;
      if (uid != null && uid.isNotEmpty) return uid;
    } catch (_) {}
    return _cachedLocalUid ?? 'usr_local_kinekt';
  }

  String? get currentEmail {
    try {
      return currentUser?.email;
    } catch (_) {}
    return null;
  }

  bool get isAuthenticated => currentUser != null && !isAnonymous;

  bool get isAnonymous => currentUser?.isAnonymous ?? true;

  String get displayName {
    final user = currentUser;
    if (user != null) {
      if (user.displayName != null && user.displayName!.isNotEmpty) {
        return user.displayName!;
      }
      if (user.email != null && user.email!.isNotEmpty) {
        return user.email!.split('@').first;
      }
    }
    return 'Athlete';
  }

  /// Sign in with Email and Password
  Future<UserCredential?> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    if (!isFirebaseAvailable) {
      throw Exception('Firebase is not initialized. Please ensure network connection.');
    }
    try {
      final cred = await auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      debugPrint('[AuthService] Signed in as: ${cred.user?.email} (${cred.user?.uid})');
      return cred;
    } on FirebaseAuthException catch (e) {
      debugPrint('[AuthService] FirebaseAuthException: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('[AuthService] Sign in error: $e');
      rethrow;
    }
  }

  /// Register a new account with Email and Password
  Future<UserCredential?> registerWithEmailPassword({
    required String email,
    required String password,
  }) async {
    if (!isFirebaseAvailable) {
      throw Exception('Firebase is not initialized.');
    }
    try {
      final cred = await auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      debugPrint('[AuthService] Created account: ${cred.user?.email}');
      return cred;
    } on FirebaseAuthException catch (e) {
      debugPrint('[AuthService] Registration error: ${e.code} - ${e.message}');
      rethrow;
    }
  }

  /// Sign in with Google Account (Native GoogleSignIn + Firebase Auth)
  Future<UserCredential?> signInWithGoogle() async {
    if (!isFirebaseAvailable) {
      throw Exception('Firebase is not initialized. Please ensure network connection.');
    }
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        // User cancelled the sign-in flow
        return null;
      }
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final cred = await auth.signInWithCredential(credential);
      debugPrint('[AuthService] Signed in with Google: ${cred.user?.email} (${cred.user?.uid})');
      return cred;
    } on FirebaseAuthException catch (e) {
      debugPrint('[AuthService] Google Sign-In FirebaseAuthException: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('[AuthService] Google Sign-In error: $e');
      rethrow;
    }
  }

  /// Sign in anonymously for zero-friction start
  Future<UserCredential?> signInAnonymously() async {
    if (!isFirebaseAvailable) return null;
    try {
      return await auth.signInAnonymously();
    } catch (e) {
      debugPrint('[AuthService] Anonymous sign in failed: $e');
      return null;
    }
  }

  /// Link existing anonymous user credentials with email and password
  Future<UserCredential?> linkAnonymousWithEmail({
    required String email,
    required String password,
  }) async {
    if (!isFirebaseAvailable) throw Exception('Firebase offline');
    final user = auth.currentUser;
    if (user == null) {
      return signInWithEmailPassword(email: email, password: password);
    }
    if (!user.isAnonymous) {
      return signInWithEmailPassword(email: email, password: password);
    }
    try {
      final credential = EmailAuthProvider.credential(
        email: email.trim(),
        password: password.trim(),
      );
      return await user.linkWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'credential-already-in-use') {
        // Fallback: Sign directly into that existing account
        return await signInWithEmailPassword(email: email, password: password);
      }
      rethrow;
    }
  }

  /// Send password reset link
  Future<void> sendPasswordResetEmail(String email) async {
    if (!isFirebaseAvailable) throw Exception('Firebase offline');
    await auth.sendPasswordResetEmail(email: email.trim());
  }

  /// Sign out
  Future<void> signOut() async {
    if (!isFirebaseAvailable) return;
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
    await auth.signOut();
    // Re-sign anonymously to maintain guest state
    await signInAnonymously();
  }
}
