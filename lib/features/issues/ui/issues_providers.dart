import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/core/data/providers.dart';
import 'package:pgos/features/issues/domain/models/issue.dart';

/// استعلام صفحة بنود — سجل (record) لأنه equatable فيسمح به
/// FutureProvider.family. تبويب «مفتوحة» يمرّر statusType=null ويُصفَّى
/// عميلًا (الريبو يقبل فلتر حالة واحدة فقط).
typedef IssuesQuery = ({
  String? projectId,
  String? statusType,
  String? query,
  int page,
});

final issuesPageProvider =
    FutureProvider.family<CachedPage<PgosIssue>, IssuesQuery>(
  (ref, query) async {
    return ref.watch(issuesRepositoryProvider).listIssues(
          projectId: query.projectId,
          statusType: query.statusType,
          query: query.query,
          page: query.page,
        );
  },
);

/// تفاصيل بند: البند + خطه الزمني. بند غير موجود = issue null.
class IssueDetailData {
  const IssueDetailData({required this.issue, required this.events});

  final PgosIssue? issue;
  final List<IssueEvent> events;
}

final issueDetailProvider =
    FutureProvider.family<IssueDetailData, String>((ref, identifier) async {
  final repo = ref.watch(issuesRepositoryProvider);
  final issue = await repo.getIssue(identifier);
  final events = issue == null
      ? const <IssueEvent>[]
      : (await repo.listEvents(identifier)).items;
  return IssueDetailData(issue: issue, events: events);
});
