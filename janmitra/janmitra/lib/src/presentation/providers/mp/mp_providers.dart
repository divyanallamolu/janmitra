import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:janmitra_ai/src/data/datasources/remote/firestore_mp_datasource.dart';
import 'package:janmitra_ai/src/data/repositories/mp/mp_dashboard_repository_impl.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/complaint.dart';
import 'package:janmitra_ai/src/domain/entities/mp/complaint_analytics.dart';
import 'package:janmitra_ai/src/domain/entities/mp/mp_dashboard_stats.dart';
import 'package:janmitra_ai/src/domain/repositories/mp/mp_dashboard_repository.dart';
import 'package:janmitra_ai/src/domain/usecases/mp/get_complaint_analytics.dart';
import 'package:janmitra_ai/src/domain/usecases/mp/get_mp_dashboard_stats.dart';
import 'package:janmitra_ai/src/domain/usecases/mp/search_mp_complaints.dart';

final Provider<FirebaseFirestore> _firestoreProvider =
    Provider<FirebaseFirestore>((_) => FirebaseFirestore.instance);

final Provider<FirestoreMpDataSource> firestoreMpDataSourceProvider =
    Provider<FirestoreMpDataSource>(
  (Ref ref) =>
      FirestoreMpDataSource(ref.watch(_firestoreProvider)),
);

final Provider<MpDashboardRepository> mpDashboardRepositoryProvider =
    Provider<MpDashboardRepository>(
  (Ref ref) =>
      MpDashboardRepositoryImpl(ref.watch(firestoreMpDataSourceProvider)),
);

final Provider<GetMpDashboardStats> getMpDashboardStatsProvider =
    Provider<GetMpDashboardStats>(
  (Ref ref) =>
      GetMpDashboardStats(ref.watch(mpDashboardRepositoryProvider)),
);

final Provider<GetComplaintAnalytics> getComplaintAnalyticsProvider =
    Provider<GetComplaintAnalytics>(
  (Ref ref) =>
      GetComplaintAnalytics(ref.watch(mpDashboardRepositoryProvider)),
);

final Provider<SearchMpComplaints> searchMpComplaintsProvider =
    Provider<SearchMpComplaints>(
  (Ref ref) =>
      SearchMpComplaints(ref.watch(mpDashboardRepositoryProvider)),
);

final StreamProvider<List<Complaint>> mpComplaintsStreamProvider =
    StreamProvider<List<Complaint>>(
  (Ref ref) {
    return ref.watch(mpDashboardRepositoryProvider).watchAllComplaints();
  },
);

final FutureProvider<MpDashboardStats> mpDashboardStatsProvider =
    FutureProvider<MpDashboardStats>(
  (Ref ref) async {
    // Refresh stats when stream updates
    ref.watch(mpComplaintsStreamProvider);
    return ref.watch(getMpDashboardStatsProvider).call();
  },
);

final FutureProvider<ComplaintAnalytics> mpComplaintAnalyticsProvider =
    FutureProvider<ComplaintAnalytics>(
  (Ref ref) async {
    // Refresh analytics when stream updates
    ref.watch(mpComplaintsStreamProvider);
    return ref.watch(getComplaintAnalyticsProvider).call();
  },
);

