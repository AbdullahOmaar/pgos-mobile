import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/core/data/repository_base.dart';
import 'package:pgos/features/issues/domain/models/issue.dart';

/// ريبو البنود — عقود v1 (§3-3): صفحات + بحث + Realtime للبنود المفتوحة.
abstract class IssuesRepository {
  Future<CachedPage<PgosIssue>> listIssues({
    String? projectId,
    String? statusType,
    String? query,
    int page = 0,
    bool forceRefresh = false,
  });

  Future<PgosIssue?> getIssue(String identifier, {bool forceRefresh = false});

  Future<CachedPage<IssueEvent>> listEvents(
    String issueIdentifier, {
    bool forceRefresh = false,
  });

  Stream<List<PgosIssue>> watchOpenIssues({String? projectId});
}

class SupabaseIssuesRepository extends RepositoryBase implements IssuesRepository {
  SupabaseIssuesRepository(super.service, super.cache);

  static const String _issueColumns =
      'id, identifier, title, description, status_name, status_type, '
      'priority_value, due_date, url, project_id, project_linear_id, '
      'assignee_id, assignee_name, labels, completed_at, updated_at, created_at';
  static const String _eventColumns =
      'id, issue_identifier, event_type, actor, before_state, after_state, created_at';

  @override
  Future<CachedPage<PgosIssue>> listIssues({
    String? projectId,
    String? statusType,
    String? query,
    int page = 0,
    bool forceRefresh = false,
  }) async {
    final from = page * RepositoryBase.pageSize;
    final to = from + RepositoryBase.pageSize - 1;
    final filters = <String, Object?>{};
    if (projectId != null) filters['project_id'] = projectId;
    if (statusType != null) filters['status_type'] = statusType;
    final result = await fetchPage<PgosIssue>(
      cacheKey: 'issues:list:${projectId ?? 'all'}:${statusType ?? 'all'}:${query ?? ''}:$from:$to',
      fetchLive: () => service.select(
        'pgos_issues',
        columns: _issueColumns,
        filters: filters,
        ilikeColumn: query == null ? null : 'title',
        ilikeQuery: query,
        orderBy: 'updated_at',
        from: from,
        to: to,
      ),
      fromJson: PgosIssue.fromJson,
      hasMore: false,
      from: from,
      to: to,
      forceRefresh: forceRefresh,
    );
    return CachedPage<PgosIssue>(
      items: result.items,
      state: result.state,
      source: result.source,
      cachedAt: result.cachedAt,
      hasMore: result.items.length == RepositoryBase.pageSize,
      from: from,
      to: to,
    );
  }

  @override
  Future<PgosIssue?> getIssue(
    String identifier, {
    bool forceRefresh = false,
  }) async {
    final page = await fetchPage<PgosIssue>(
      cacheKey: 'issues:one:$identifier',
      fetchLive: () => service.select(
        'pgos_issues',
        columns: _issueColumns,
        filters: <String, Object?>{'identifier': identifier},
        from: 0,
        to: 0,
      ),
      fromJson: PgosIssue.fromJson,
      hasMore: false,
      forceRefresh: forceRefresh,
    );
    return page.items.isEmpty ? null : page.items.first;
  }

  @override
  Future<CachedPage<IssueEvent>> listEvents(
    String issueIdentifier, {
    bool forceRefresh = false,
  }) async {
    return fetchPage<IssueEvent>(
      cacheKey: 'issues:events:$issueIdentifier',
      fetchLive: () => service.select(
        'pgos_issue_events',
        columns: _eventColumns,
        filters: <String, Object?>{'issue_identifier': issueIdentifier},
        orderBy: 'created_at',
        from: 0,
        to: 99,
      ),
      fromJson: IssueEvent.fromJson,
      hasMore: false,
      forceRefresh: forceRefresh,
    );
  }

  @override
  Stream<List<PgosIssue>> watchOpenIssues({String? projectId}) {
    final filters = <String, Object?>{};
    if (projectId != null) filters['project_id'] = projectId;
    return service
        .stream(
          'pgos_issues',
          columns: _issueColumns,
          primaryKey: 'id',
          filters: filters,
        )
        .map(
          (rows) => rows
              .map(PgosIssue.fromJson)
              .where((issue) => !issue.isDone)
              .toList(),
        );
  }
}
