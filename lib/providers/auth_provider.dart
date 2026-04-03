import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';
import '../models/service_listing.dart';

enum AuthStatus { unknown, authenticated, unauthenticated, emailUnverified }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  AuthStatus _status = AuthStatus.unknown;
  User? _firebaseUser;
  UserProfile? _userProfile;
  bool _locationNotifications = true;
  bool _isLoading = false;
  String? _errorMessage;

  AuthStatus get status => _status;
  User? get firebaseUser => _firebaseUser;
  UserProfile? get userProfile => _userProfile;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get locationNotifications => _locationNotifications;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  String get userName =>
      _userProfile?.name ?? _firebaseUser?.displayName ?? 'User';
  String get userEmail => _userProfile?.email ?? _firebaseUser?.email ?? '';
  String get uid => _firebaseUser?.uid ?? '';
  bool get isEmailVerified => _firebaseUser?.emailVerified ?? false;

  AuthProvider() {
    _init();
  }

  void _init() {
    // Listen to Firebase auth state changes
    _authService.authStateChanges.listen((user) async {
      _firebaseUser = user;
      if (user == null) {
        _status = AuthStatus.unauthenticated;
        _userProfile = null;
      } else if (!user.emailVerified) {
        _status = AuthStatus.emailUnverified;
      } else {
        _status = AuthStatus.authenticated;
        _userProfile = await _authService.getUserProfile(user.uid);
      }
      notifyListeners();
    });
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _locationNotifications = prefs.getBool('locationNotifications') ?? true;
    notifyListeners();
  }

  /// Sign up
  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _authService.signUp(name: name, email: email, password: password);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _friendlyError(e.code);
      _setLoading(false);
      return false;
    } catch (_) {
      _errorMessage = 'Something went wrong. Please check your connection.';
      _setLoading(false);
      return false;
    }
  }

  /// Sign in
  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _authService.signIn(email: email, password: password);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _friendlyError(e.code);
      _setLoading(false);
      return false;
    } catch (_) {
      _errorMessage = 'Something went wrong. Please check your connection.';
      _setLoading(false);
      return false;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    await _authService.signOut();
  }

  /// Resend verification email
  Future<void> resendVerification() async {
    await _authService.sendVerificationEmail();
  }

  /// Check if email is verified (call after user clicks link)
  Future<void> refreshVerification() async {
    await _firebaseUser?.reload();
    _firebaseUser = _authService.currentUser;
    if (_firebaseUser?.emailVerified == true) {
      _status = AuthStatus.authenticated;
      _userProfile = await _authService.getUserProfile(_firebaseUser!.uid);
      notifyListeners();
    }
  }

  void toggleLocationNotifications() async {
    _locationNotifications = !_locationNotifications;
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool('locationNotifications', _locationNotifications);
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  String _friendlyError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-credential':
        return 'Incorrect email or password. Please try again.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'network-request-failed':
        return 'Network error. Please check your connection.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'Email/password sign-in is not enabled. Contact support.';
      default:
        return 'Something went wrong ($code). Please try again.';
    }
  }
}
