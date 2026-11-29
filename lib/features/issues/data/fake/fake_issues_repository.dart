import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/features/issues/data/issues_repository.dart';
import 'package:pgos/features/issues/domain/models/issue.dart';

/// وهمي للاختبارات — بنود ثابتة بشكل صفوف حقيقية.
class FakeIssuesRepository implements IssuesRepository {
  FakeIssuesRepository({List<PgosIssue>? issues}) : _issues = issues ?? _defaultIssues;

  final List<PgosIssue> _issues;

  static final List<PgosIssue> _defaultIssues = <PgosIssue>[
    PgosIssue(
      id: 'a1111111-1111-1111-1111-111111111111',
      identifier: '3A-944',
      title: 'مجمّع التفكير والتخطيط',
      statusName: 'Backlog',
      statusType: IssueStatusType.backlog,
      priorityValue: 2,
      labels: const <String>['Phase 2'],
      updatedAt: DateTime.utc(2026, 11, 29),
      createdAt: DateTime.utc(2026, 11, 26),
    ),
    PgosIssue(
      id: 'a2222222-2222-2222-2222-222222222222',
      identifier: '3A-948',
      title: 'إصلاح استيراد الطلاب الجماعي',
      statusName: 'Done',
      statusType: IssueStatusType.completed,
      priorityValue: 3,
      labels: const <String>['Phase 2'],
      completedAt: DateTime.utc(2026, 11, 29),
      updatedAt: DateTime.utc(2026, 11, 29),
      createdAt: DateTime.utc(2026, 11, 27),
    ),
  ];

  @override
  Future<CachedPage<PgosIssue>> listIssues({
    String? projectId,
    String? statusType,
    String? query,
    int page = 0,
    bool forceRefresh = false,
  }) async {
    var items = _issues;
    if (statusType != null) {
      items = items.where((i) => i.statusType.name == statusType).toList();
    }
    if (query != null && query.isNotEmpty) {
      items = items.where((i) => i.title.contains(query)).toList();
    }
    return CachedPage<PgosIssue>(
      items: items,
      state: items.isEmpty ? CacheState.empty : CacheState.fresh,
      source: DataSource.live,
    );
  }

  @override
  Future<PgosIssue?> getIssue(String identifier, {bool forceRefresh = false}) async {
    for (final issue in _issues) {
      if (issue.identifier == identifier) return issue;
    }
    return null;
  }

  @override
  Future<CachedPage<IssueEvent>> listEvents(
    String issueIdentifier, {
    bool forceRefresh = false,
  }) async {
    return const CachedPage<IssueEvent>(
      items: <IssueEvent>[],
      state: CacheState.empty,
      source: DataSource.live,
    );
  }

  @override
  Stream<List<PgosIssue>> watchOpenIssues({String? projectId}) {
    return Stream<List<PgosIssue>>.value(
      _issues.where((i) => !i.isDone).toList(),
    );
  }
}
