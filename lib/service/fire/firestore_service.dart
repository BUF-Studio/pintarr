import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

class FirestoreService {
  FirestoreService._();
  static final instance = FirestoreService._();

  Future<void> setData({
    required String path,
    required Map<String, dynamic> data,
  }) async {
    final reference = FirebaseFirestore.instance.doc(path);
    print('firestoreService setData: $path: $data');
    print('$path: $data');
    await reference.set(data);
  }

  Future<List<T>> getCollectionBatched<T>({
    required String path,
    required T Function(Map<String, dynamic> data, String id) builder,
    Query Function(Query query)? queryBuilder,
    int batchSize = 100,
  }) async {
    Query query = FirebaseFirestore.instance.collection(path);
    if (queryBuilder != null) {
      query = queryBuilder(query);
    }

    final List<T> allResults = [];
    DocumentSnapshot? lastDoc;

    while (true) {
      Query pageQuery = query.limit(batchSize);
      if (lastDoc != null) {
        pageQuery = pageQuery.startAfterDocument(lastDoc);
      }

      final QuerySnapshot snapshot = await pageQuery.get();
      if (snapshot.docs.isEmpty) break;

      for (final doc in snapshot.docs) {
        allResults.add(
          builder(doc.data() as Map<String, dynamic>, doc.id),
        );
      }

      lastDoc = snapshot.docs.last;
      if (snapshot.docs.length < batchSize) break;
    }

    return allResults;
  }

  Future<void> updateData({
    required String path,
    required Map<String, dynamic> data,
  }) async {
    final reference = FirebaseFirestore.instance.doc(path);
    print('firestoreService updateData: $path: $data');
    await reference.update(data);
  }

  Future<String> addData({
    required String path,
    required Map<String, dynamic> data,
  }) async {
    final reference = FirebaseFirestore.instance.collection(path);
    print('$path: $data');
    final id = await reference.add(data);
    return id.id;
  }

  Future<List<T>> getCollection<T>({
    required String path,
    required T Function(Map<String, dynamic> data, String id) builder,
    Query Function(Query query)? queryBuilder,

    // required Map<String, dynamic> data,
  }) async {
    Query query = FirebaseFirestore.instance.collection(path);
    if (queryBuilder != null) {
      query = queryBuilder(query);
    }
    // print('$path: $data');
    final data = await query.get();
    return data.docs
        .map((snapshot) =>
            builder(snapshot.data() as Map<String, dynamic>, snapshot.id))
        .where((value) => value != null)
        .toList();
  }

  // Future<List<T>> getData<T>({
  //   required String path,
  //   required T builder(Map<String, dynamic> data),

  //   // required Map<String, dynamic> data,
  // }) async {
  //   final reference = FirebaseFirestore.instance.collection(path);
  //   // print('$path: $data');
  //   final data = await reference.get();
  //   return data.docs
  //       .map((snapshot) => builder(snapshot.data()))
  //       .where((value) => value != null)
  //       .toList();
  // }

  Future<void> deleteData({required String path}) async {
    final reference = FirebaseFirestore.instance.doc(path);
    print('delete: $path');
    await reference.delete();
  }

  Future<void> getDocument({required String path}) async {
    final reference = FirebaseFirestore.instance.doc(path);
    await reference.get();
  }

  Stream<List<T>> collectionStream<T>({
    required String path,
    required T Function(Map<String, dynamic> data, String documentID) builder,
    Query? Function(Query query)? queryBuilder,
    int Function(T lhs, T rhs)? sort,
  }) {
    Query query = FirebaseFirestore.instance.collection(path);
    if (queryBuilder != null) {
      query = queryBuilder(query)!;
    }
    final Stream<QuerySnapshot> snapshots = query.snapshots();
    return snapshots.map((snapshot) {
      final result = snapshot.docs
          .map((snapshot) =>
              builder(snapshot.data() as Map<String, dynamic>, snapshot.id))
          .where((value) => value != null)
          .toList();
      if (sort != null) {
        result.sort(sort);
      }
      return result;
    });
  }

  Stream<T> documentStream<T>({
    required String path,
    required T Function(Map<String, dynamic> data, String documentID) builder,
  }) {
    print(path);
    final DocumentReference reference = FirebaseFirestore.instance.doc(path);
    final Stream<DocumentSnapshot> snapshots = reference.snapshots();
    return snapshots.map((snapshot) =>
        builder(snapshot.data() as Map<String, dynamic>, snapshot.id));
  }
}

abstract class FirecoreBase {
  Future<FirebaseApp> init();
}

class Firecore implements FirecoreBase {
  @override
  Future<FirebaseApp> init() async => await Firebase.initializeApp();
}
