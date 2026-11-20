import 'package:flutter_test/flutter_test.dart';
import 'package:kinekt_app/firebase_options.dart';
import 'package:kinekt_app/services/auth_service.dart';
import 'package:kinekt_app/services/firestore_data_service.dart';
import 'package:kinekt_app/services/fitness_data_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FirebaseOptions & Default Options Tests', () {
    test('DefaultFirebaseOptions returns configured Android and iOS options', () {
      final androidOptions = DefaultFirebaseOptions.android;
      expect(androidOptions.projectId, isNotEmpty);
      expect(androidOptions.apiKey, isNotEmpty);
      expect(androidOptions.appId, isNotEmpty);

      final current = DefaultFirebaseOptions.currentPlatform;
      expect(current.projectId, isNotEmpty);
    });
  });

  group('AuthService Tests', () {
    test('AuthService maintains singleton instance', () {
      final auth1 = AuthService();
      final auth2 = AuthService();
      expect(identical(auth1, auth2), isTrue);
    });

    test('AuthService handles offline / uninitialized state gracefully', () {
      final auth = AuthService();
      expect(auth.isAnonymous, isTrue);
      expect(auth.isAuthenticated, isFalse);
      expect(auth.displayName, isNotEmpty);
      expect(auth.currentUserId, isNotEmpty);
    });

    test('signInWithGoogle throws clean exception when uninitialized', () async {
      final auth = AuthService();
      expect(() => auth.signInWithGoogle(), throwsA(isA<Exception>()));
    });
  });

  group('FirestoreDataService & Offline Fallback Tests', () {
    test('FirestoreDataService maintains singleton instance', () {
      final firestore1 = FirestoreDataService();
      final firestore2 = FirestoreDataService();
      expect(identical(firestore1, firestore2), isTrue);
    });

    test('FirestoreDataService sync methods execute safely without crash', () async {
      final firestore = FirestoreDataService();
      final workout = CompletedWorkoutRecord(
        id: 'test_session_01',
        title: 'Full Body HIIT',
        date: DateTime.now(),
        durationSeconds: 300,
        calories: 45,
        reps: 20,
      );

      // Should complete gracefully without throwing unhandled exceptions
      await firestore.syncWorkout(workout);
      await firestore.syncWeight(WeightRecord(date: DateTime.now(), weightKg: 72.5));
      await firestore.syncCustomRoutine('custom_01', 'Core Burner', ['A01', 'A02']);
    });
  });
}
