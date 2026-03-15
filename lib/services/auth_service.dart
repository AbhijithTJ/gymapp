import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'session_service.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final SessionService _sessionService = SessionService();

  // Login with email and password
  Future<User?> loginWithEmail(String email, String password) async {
    try {
      UserCredential userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Save session with role
      if (userCredential.user != null) {
        final role = await _getUserRole(userCredential.user!.uid);
        await _sessionService.saveUserSession(
          uid: userCredential.user!.uid,
          email: userCredential.user!.email ?? '',
          displayName: userCredential.user!.displayName ?? email,
          role: role,
        );
      }
      
      // Log login activity to Firestore
      await _logLoginActivity(userCredential.user);
      
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Register new user
  Future<User?> registerWithEmail(String email, String password, String displayName) async {
    try {
      UserCredential userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Save session
      if (userCredential.user != null) {
        await _sessionService.saveUserSession(
          uid: userCredential.user!.uid,
          email: userCredential.user!.email ?? '',
          displayName: displayName,
        );
      }
      
      // Create user document in Firestore
      await _createUserDocument(userCredential.user, displayName);
      
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      await _firebaseAuth.signOut();
      await _sessionService.clearUserSession();
    } catch (e) {
      throw 'Failed to logout: $e';
    }
  }

  // Get current user
  User? getCurrentUser() {
    return _firebaseAuth.currentUser;
  }

  // Get user role from Firestore
  Future<String> _getUserRole(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return doc['role'] ?? 'staff';
      }
      return 'staff';
    } catch (e) {
      print('Error getting user role: $e');
      return 'staff';
    }
  }

  // Check if user is logged in
  bool isUserLoggedIn() {
    return _firebaseAuth.currentUser != null;
  }

  // Check session
  Future<bool> hasValidSession() async {
    return await _sessionService.isUserLoggedIn();
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Create user document in Firestore
  Future<void> _createUserDocument(User? user, String displayName) async {
    if (user == null) return;
    
    try {
      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'email': user.email,
        'displayName': displayName,
        'createdAt': FieldValue.serverTimestamp(),
        'role': 'member', // Default role
      });
    } catch (e) {
      print('Error creating user document: $e');
    }
  }

  // Log login activity
  Future<void> _logLoginActivity(User? user) async {
    if (user == null) return;
    
    try {
      await _firestore.collection('login_logs').add({
        'uid': user.uid,
        'email': user.email,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error logging login activity: $e');
    }
  }

  // Get user data from Firestore
  Future<Map<String, dynamic>?> getUserData(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
      return doc.data() as Map<String, dynamic>?;
    } catch (e) {
      print('Error getting user data: $e');
      return null;
    }
  }

  // Handle Firebase Auth exceptions
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'user-disabled':
        return 'User account has been disabled.';
      case 'email-already-in-use':
        return 'Email is already in use.';
      case 'weak-password':
        return 'Password is too weak.';
      default:
        return 'Authentication error: ${e.message}';
    }
  }
}
