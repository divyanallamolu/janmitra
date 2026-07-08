import 'package:janmitra_ai/src/domain/entities/issue.dart';

abstract class IssueRepository {
  Future<void> submitIssue(Issue issue);
  Stream<List<Issue>> watchIssues();
}
