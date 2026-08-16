import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import 'user_preferences.dart';

/// Loads and saves `profileData/{uid}` (health history, physiology).
class UserProfileFirestoreService {
  UserProfileFirestoreService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  static const collectionName = 'profileData';

  /// Legacy shared document used before per-user profiles (read fallback only).
  static const legacyDocId = 'kIc2MRTBCffsr24wlpGw';

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  String? get _uid => _auth.currentUser?.uid;

  DocumentReference<Map<String, dynamic>>? _userDocRef() {
    final uid = _uid;
    if (uid == null) return null;
    return _firestore.collection(collectionName).doc(uid);
  }

  /// Full profile document for the signed-in user, or null if unavailable.
  Future<Map<String, dynamic>?> load() async {
    if (Firebase.apps.isEmpty) return null;

    final ref = _userDocRef();
    if (ref == null) return null;

    try {
      final snap = await ref.get();
      if (snap.exists) {
        final data = snap.data();
        if (data != null && data.isNotEmpty) return data;
      }

      // Migration: read legacy shared doc if the user doc is empty.
      final legacy = await _firestore
          .collection(collectionName)
          .doc(legacyDocId)
          .get();
      if (legacy.exists) {
        final data = legacy.data();
        if (data != null && data.isNotEmpty) return data;
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  /// Health questionnaire from Firestore when signed in; otherwise [localFallback].
  Future<({Map<String, dynamic> map, bool fromFirestore})> loadHealthQuestionnaire({
    required Map<String, dynamic> localFallback,
  }) async {
    final doc = await load();
    if (doc == null) {
      return (map: localFallback, fromFirestore: false);
    }

    final fromCloud = healthQuestionnaireFromProfileDoc(doc);
    if (_hasAnyHealthData(fromCloud)) {
      return (map: fromCloud, fromFirestore: true);
    }
    return (map: localFallback, fromFirestore: false);
  }

  Future<void> save(Map<String, dynamic> data) async {
    final ref = _userDocRef();
    if (ref == null) {
      throw StateError('You must be signed in to save profile to Firebase.');
    }
    await ref.set(data, SetOptions(merge: true));
  }

  static bool _hasAnyHealthData(Map<String, dynamic> m) {
    for (var i = 1; i <= 6; i++) {
      if (m['healthHistory$i'] == true) return true;
    }
    final notes = m['healthHistoryFRQ'];
    if (notes is String && notes.trim().isNotEmpty) return true;
    return false;
  }

  /// Parses `healthHistory1`…`6` and `healthHistoryFRQ` from a profile document.
  static Map<String, dynamic> healthQuestionnaireFromProfileDoc(
    Map<String, dynamic> d,
  ) {
    final out = Map<String, dynamic>.from(
      UserPreferences.defaultHealthQuestionnaireMap(),
    );
    var foundFlat = false;
    for (var i = 1; i <= 6; i++) {
      final k = 'healthHistory$i';
      if (d.containsKey(k)) {
        out[k] = readBool(d[k]);
        foundFlat = true;
      }
    }
    if (d.containsKey('healthHistoryFRQ')) {
      final v = d['healthHistoryFRQ'];
      out['healthHistoryFRQ'] = v is String ? v : (v?.toString() ?? '');
      foundFlat = true;
    }
    if (!foundFlat) {
      final nested = d['healthQuestionnaire'];
      if (nested is Map) {
        for (final e in nested.entries) {
          if (e.key is String) out[e.key as String] = e.value;
        }
      }
    }
    UserPreferences.migrateLegacyHealthQuestionnaireKeys(out);
    return out;
  }

  static bool readBool(dynamic v, [bool fallback = false]) {
    if (v is bool) return v;
    if (v is int) return v != 0;
    if (v is num) return v != 0;
    return fallback;
  }

  static double? readDouble(dynamic v) {
    if (v == null) return null;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString());
  }

  static int? readInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is double) return v.round();
    if (v is num) return v.round();
    return int.tryParse(v.toString());
  }
}
