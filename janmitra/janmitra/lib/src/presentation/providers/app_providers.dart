import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:janmitra_ai/src/data/datasources/remote/firebase_auth_datasource.dart';
import 'package:janmitra_ai/src/data/datasources/remote/firestore_complaint_datasource.dart';
import 'package:janmitra_ai/src/data/datasources/remote/firestore_datasource.dart';
import 'package:janmitra_ai/src/data/datasources/remote/storage_datasource.dart';
import 'package:janmitra_ai/src/data/repositories/auth_repository_impl.dart';
import 'package:janmitra_ai/src/data/repositories/issue_repository_impl.dart';
import 'package:janmitra_ai/src/domain/repositories/auth_repository.dart';
import 'package:janmitra_ai/src/domain/repositories/issue_repository.dart';
import 'package:janmitra_ai/src/services/ai/gemini_service.dart';

final Provider<FirebaseAuth> firebaseAuthProvider = Provider<FirebaseAuth>(
  (Ref ref) => FirebaseAuth.instance,
);

final Provider<FirebaseFirestore> firestoreProvider = Provider<FirebaseFirestore>(
  (Ref ref) => FirebaseFirestore.instance,
);

final Provider<FirebaseStorage> storageProvider = Provider<FirebaseStorage>(
  (Ref ref) => FirebaseStorage.instance,
);

final Provider<FirebaseAuthDataSource> firebaseAuthDataSourceProvider =
    Provider<FirebaseAuthDataSource>(
  (Ref ref) {
    return FirebaseAuthDataSource(ref.watch(firebaseAuthProvider));
  },
);

final Provider<FirestoreComplaintDataSource> firestoreComplaintDataSourceProvider =
    Provider<FirestoreComplaintDataSource>(
  (Ref ref) {
    return FirestoreComplaintDataSource(ref.watch(firestoreProvider));
  },
);

final Provider<FirestoreDataSource> firestoreDataSourceProvider =
    Provider<FirestoreDataSource>(
  (Ref ref) {
    return FirestoreDataSource(ref.watch(firestoreProvider));
  },
);

final Provider<StorageDataSource> storageDataSourceProvider =
    Provider<StorageDataSource>(
  (Ref ref) {
    return StorageDataSource(ref.watch(storageProvider));
  },
);

final Provider<AuthRepository> authRepositoryProvider = Provider<AuthRepository>(
  (Ref ref) {
    return AuthRepositoryImpl(ref.watch(firebaseAuthDataSourceProvider));
  },
);

final Provider<IssueRepository> issueRepositoryProvider = Provider<IssueRepository>(
  (Ref ref) {
    return IssueRepositoryImpl(ref.watch(firestoreDataSourceProvider));
  },
);

final Provider<GeminiService> geminiServiceProvider = Provider<GeminiService>(
  (Ref ref) => const GeminiService(),
);

