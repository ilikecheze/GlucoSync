import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

typedef FromJson<T> = T Function(Map<String, dynamic> json, String id);
typedef ToJson<T> = Map<String, dynamic> Function(T value);

/// Lightweight Firebase (Auth + Firestore) data helper.
///
/// - Uses Firestore converters for type-safe reads/writes.
/// - Wraps Firebase exceptions into a single exception type.
class FirebaseDataService {
  FirebaseDataService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : firestore = firestore ?? FirebaseFirestore.instance,
        auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore firestore;
  final FirebaseAuth auth;

  String? get uid => auth.currentUser?.uid;

  static FieldValue get serverTimestamp => FieldValue.serverTimestamp();

  CollectionReference<T> collection<T>(
    String path, {
    required FromJson<T> fromJson,
    required ToJson<T> toJson,
  }) {
    return firestore.collection(path).withConverter<T>(
          fromFirestore: (snap, _) {
            final data = snap.data();
            if (data == null) {
              throw FirebaseDataException(
                'missing-data',
                'Document data was null for ${snap.reference.path}',
              );
            }
            return fromJson(data, snap.id);
          },
          toFirestore: (value, _) => toJson(value),
        );
  }

  DocumentReference<T> doc<T>(
    String path, {
    required FromJson<T> fromJson,
    required ToJson<T> toJson,
  }) {
    return firestore.doc(path).withConverter<T>(
          fromFirestore: (snap, _) {
            final data = snap.data();
            if (data == null) {
              throw FirebaseDataException(
                'missing-data',
                'Document data was null for ${snap.reference.path}',
              );
            }
            return fromJson(data, snap.id);
          },
          toFirestore: (value, _) => toJson(value),
        );
  }

  Future<T?> getDoc<T>(
    DocumentReference<T> ref, {
    GetOptions? options,
  }) async {
    try {
      final snap = await ref.get(options);
      return snap.data();
    } on FirebaseException catch (e) {
      throw FirebaseDataException.fromFirebaseException(e);
    }
  }

  Stream<T?> watchDoc<T>(DocumentReference<T> ref) {
    return ref.snapshots().map((s) => s.data());
  }

  Stream<List<T>> watchCollection<T>(
    Query<T> query, {
    int? limit,
  }) {
    final q = limit == null ? query : query.limit(limit);
    return q.snapshots().map((s) => s.docs.map((d) => d.data()).toList());
  }

  Future<void> setDoc<T>(
    DocumentReference<T> ref,
    T value, {
    SetOptions? options,
  }) async {
    try {
      await ref.set(value, options);
    } on FirebaseException catch (e) {
      throw FirebaseDataException.fromFirebaseException(e);
    }
  }

  Future<void> updateDocRaw(
    DocumentReference<Map<String, dynamic>> ref,
    Map<String, dynamic> data,
  ) async {
    try {
      await ref.update(data);
    } on FirebaseException catch (e) {
      throw FirebaseDataException.fromFirebaseException(e);
    }
  }

  Future<void> deleteDoc(DocumentReference<Object?> ref) async {
    try {
      await ref.delete();
    } on FirebaseException catch (e) {
      throw FirebaseDataException.fromFirebaseException(e);
    }
  }

  Future<DocumentReference<T>> add<T>(
    CollectionReference<T> ref,
    T value,
  ) async {
    try {
      return await ref.add(value);
    } on FirebaseException catch (e) {
      throw FirebaseDataException.fromFirebaseException(e);
    }
  }

  Future<R> runTransaction<R>(
    TransactionHandler<R> handler, {
    Duration timeout = const Duration(seconds: 30),
    int maxAttempts = 5,
  }) async {
    try {
      return await firestore.runTransaction<R>(
        handler,
        timeout: timeout,
        maxAttempts: maxAttempts,
      );
    } on FirebaseException catch (e) {
      throw FirebaseDataException.fromFirebaseException(e);
    }
  }
}

class FirebaseDataException implements Exception {
  FirebaseDataException(this.code, this.message, {this.original});

  final String code;
  final String message;
  final Object? original;

  factory FirebaseDataException.fromFirebaseException(FirebaseException e) {
    return FirebaseDataException(
      e.code,
      e.message ?? 'Firebase error (${e.plugin}/${e.code})',
      original: e,
    );
  }

  @override
  String toString() => 'FirebaseDataException($code): $message';
}

