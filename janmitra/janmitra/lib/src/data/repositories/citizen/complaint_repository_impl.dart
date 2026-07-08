import 'package:janmitra_ai/src/data/datasources/remote/firestore_complaint_datasource.dart';
import 'package:janmitra_ai/src/data/models/citizen/complaint_model.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/citizen_dashboard_stats.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/complaint.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/complaint_status.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/submission_type.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/complaint_location.dart';
import 'package:janmitra_ai/src/domain/repositories/citizen/complaint_repository.dart';
import 'package:janmitra_ai/src/data/datasources/dataset_local_datasource.dart';

class ComplaintRepositoryImpl implements ComplaintRepository {
  ComplaintRepositoryImpl(this._dataSource);

  final FirestoreComplaintDataSource _dataSource;

  @override
  Future<void> submitComplaint(Complaint complaint) {
    final ComplaintModel payload = ComplaintModel(
      id: complaint.id,
      title: complaint.title,
      description: complaint.description,
      languageCode: complaint.languageCode,
      submissionType: complaint.submissionType,
      status: complaint.status,
      createdAt: complaint.createdAt,
      transcript: complaint.transcript,
      imagePath: complaint.imagePath,
      imageUrl: complaint.imageUrl,
      audioPath: complaint.audioPath,
      audioUrl: complaint.audioUrl,
      location: complaint.location,
      severity: complaint.severity,
      aiSummary: complaint.aiSummary,
      intelligence: complaint.intelligence,
    );
    return _dataSource.submitComplaint(payload);
  }

  @override
  Stream<List<Complaint>> watchComplaints() async* {
    await for (final complaints in _dataSource.watchComplaints()) {
      if (complaints.isEmpty) {
        // Fallback for Hackathon Demo: If Firestore is empty, load local dataset
        final datasetSource = DatasetLocalDataSourceImpl();
        final localComplaints = await datasetSource.getComplaints();
        
        yield localComplaints.take(15).map((record) => Complaint(
          id: record.complaintId,
          title: record.recommendedProject,
          description: record.complaintText,
          languageCode: 'en',
          submissionType: SubmissionType.text,
          status: record.status.toLowerCase() == 'resolved' ? ComplaintStatus.resolved : ComplaintStatus.underReview,
          createdAt: DateTime.tryParse(record.submissionDate) ?? DateTime.now(),
          location: ComplaintLocation(village: record.village, district: record.district, state: 'Andhra Pradesh'),
          severity: record.severity,
        )).toList();
      } else {
        yield complaints;
      }
    }
  }

  @override
  Future<CitizenDashboardStats> getDashboardStats() async {
    final List<Complaint> complaints = await watchComplaints().first;

    int processingCount = 0;
    int underReviewCount = 0;
    int resolvedCount = 0;

    for (final Complaint complaint in complaints) {
      switch (complaint.status) {
        case ComplaintStatus.processing:
          processingCount++;
        case ComplaintStatus.underReview:
          underReviewCount++;
        case ComplaintStatus.resolved:
          resolvedCount++;
        case ComplaintStatus.draft:
        case ComplaintStatus.submitted:
        case ComplaintStatus.inProgress:
          break;
      }
    }

    return CitizenDashboardStats(
      totalSubmitted: complaints.length,
      processingCount: processingCount,
      underReviewCount: underReviewCount,
      resolvedCount: resolvedCount,
      recentComplaints: complaints.take(5).toList(),
    );
  }
}
