import 'package:janmitra_ai/src/data/datasources/remote/firestore_datasource.dart';
import 'package:janmitra_ai/src/data/models/issue_model.dart';
import 'package:janmitra_ai/src/domain/entities/issue.dart';
import 'package:janmitra_ai/src/domain/repositories/issue_repository.dart';

class IssueRepositoryImpl implements IssueRepository {
  IssueRepositoryImpl(this._firestoreDataSource);

  final FirestoreDataSource _firestoreDataSource;

  @override
  Future<void> submitIssue(Issue issue) {
    final IssueModel payload = IssueModel(
      id: issue.id,
      title: issue.title,
      description: issue.description,
      languageCode: issue.languageCode,
    );
    return _firestoreDataSource.submitIssue(payload);
  }

  @override
  Stream<List<Issue>> watchIssues() => _firestoreDataSource.watchIssues();
}
