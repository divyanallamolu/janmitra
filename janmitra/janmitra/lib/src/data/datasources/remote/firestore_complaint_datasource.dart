import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:janmitra_ai/src/data/models/citizen/complaint_model.dart';

class FirestoreComplaintDataSource {
  FirestoreComplaintDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _complaints =>
      _firestore.collection('complaints');

  Future<void> submitComplaint(ComplaintModel complaint) {
    return _complaints.doc(complaint.id).set(complaint.toJson());
  }

  Future<void> updateIntelligence({
    required String complaintId,
    required Map<String, dynamic> intelligence,
    required Map<String, dynamic> topLevelFields,
  }) {
    return _complaints.doc(complaintId).set(
      <String, dynamic>{
        ...topLevelFields,
        'intelligence': intelligence,
        'updatedAt': DateTime.now().toIso8601String(),
      },
      SetOptions(merge: true),
    );
  }

  Stream<List<ComplaintModel>> watchComplaints() {
    return _complaints
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((QuerySnapshot<Map<String, dynamic>> snapshot) {
      return snapshot.docs
          .map((QueryDocumentSnapshot<Map<String, dynamic>> doc) {
        final Map<String, dynamic> payload = doc.data();
        payload['id'] = doc.id;
        return ComplaintModel.fromJson(payload);
      }).toList();
    });
  }
}
