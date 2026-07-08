import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:janmitra_ai/src/data/models/issue_model.dart';

class FirestoreDataSource {
  FirestoreDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _issues =>
      _firestore.collection('issues');

  Future<void> submitIssue(IssueModel issue) {
    return _issues.doc(issue.id).set(issue.toJson());
  }

  Stream<List<IssueModel>> watchIssues() {
    return _issues.snapshots().map(
      (QuerySnapshot<Map<String, dynamic>> snapshot) {
        return snapshot.docs
            .map((QueryDocumentSnapshot<Map<String, dynamic>> doc) {
          final Map<String, dynamic> payload = doc.data();
          payload['id'] = doc.id;
          return IssueModel.fromJson(payload);
        }).toList();
      },
    );
  }
}
