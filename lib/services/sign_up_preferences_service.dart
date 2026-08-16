import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Persists onboarding/settings to `signUpPreferences/{uid}`.
class SignUpPreferencesService {
  SignUpPreferencesService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  static const collectionName = 'signUpPreferences';

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  String? get _uid => _auth.currentUser?.uid;

  DocumentReference<Map<String, dynamic>>? _docRef() {
    final uid = _uid;
    if (uid == null) return null;
    return _firestore.collection(collectionName).doc(uid);
  }

  /// Loads cloud preferences for the signed-in user, or null if unavailable.
  Future<Map<String, dynamic>?> load() async {
    final ref = _docRef();
    if (ref == null) return null;
    try {
      final snap = await ref.get();
      return snap.data();
    } catch (_) {
      return null;
    }
  }

  /// Saves preference fields for the signed-in user.
  Future<void> save({
    required int entrainmentLength,
    required bool hapticFeedback,
    required bool heartRateAlerts,
    required bool sessionReminders,
    String? musicPreference,
  }) async {
    final ref = _docRef();
    if (ref == null) {
      throw StateError('You must be signed in to save preferences.');
    }

    final data = <String, dynamic>{
      'entrainmentLength': entrainmentLength,
      'hapticFeedback': hapticFeedback,
      'heartRateAlerts': heartRateAlerts,
      'sessionReminders': sessionReminders,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (musicPreference != null) {
      data['musicPreference'] = musicPreference;
    }

    await ref.set(data, SetOptions(merge: true));
  }

  /// Writes only `musicPreference` (merge) for the signed-in user.
  Future<void> saveMusicPreference(String musicPreference) async {
    final ref = _docRef();
    if (ref == null) {
      throw StateError('You must be signed in to save preferences.');
    }

    await ref.set(
      {
        'musicPreference': musicPreference,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }
}
