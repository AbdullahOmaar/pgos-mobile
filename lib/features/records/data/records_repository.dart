import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/core/data/repository_base.dart';
import 'package:pgos/features/records/domain/models/records.dart';

/// ريبو السجل — عقود v1 (§3): SSOT للشاشات، قراءة فقط.
/// كل قائمة بترتيب ثابت وصفحات range — الدفتر بيتجاب مرتبًا بـseq
/// تصاعديًا لحد 1,000 قيد (سقف PostgREST) وفحص الترابط بيتم على
/// النافذة المتجابة دي وبيتوثق كده في الشاشة.
abstract class RecordsRepository {
  Future<CachedPage<HqDecision>> decisions({bool forceRefresh = false});

  Future<HqDecision?> decision(String id);

  Future<CachedPage<PgosRelease>> releases({bool forceRefresh = false});

  Future<CachedPage<ChecklistItem>> checklist({bool forceRefresh = false});

  Future<CachedPage<PgosRecord>> records({bool forceRefresh = false});

  Future<CachedPage<LedgerEntry>> ledger({bool forceRefresh = false});

  Future<CachedPage<Sprint>> sprints({bool forceRefresh = false});

  Future<CachedPage<SprintItem>> sprintItems(
    String sprintId, {
    bool forceRefresh = false,
  });
}

class SupabaseRecordsRepository extends RepositoryBase
    implements RecordsRepository {
  SupabaseRecordsRepository(super.service, super.cache);

  static const String _decisionColumns =
      'id, heading, body, category, effective_date, source, '
      'created_at, updated_at, rationale';
  static const String _releaseColumns =
      'id, name, project_id, status, released_at, description, '
      'metadata, created_at, updated_at';
  static const String _checklistColumns =
      'id, check_number, category, title, how_to_verify, '
      'teacher_status, teacher_evidence, nounou_status, nounou_evidence, '
      'pgos_status, pgos_evidence, aiba_status, aiba_evidence, notes, '
      'project_statuses, created_at, updated_at';
  static const String _recordColumns =
      'id, kind, title, body, metadata, created_at';
  static const String _ledgerColumns =
      'id, seq, prev_hash, entry_hash, entry, created_at';
  static const String _sprintColumns =
      'id, title, points, range_text, projects, created_at, updated_at';
  static const String _sprintItemColumns =
      'sprint_id, issue_identifier, sort_order';

  @override
  Future<CachedPage<HqDecision>> decisions({bool forceRefresh = false}) {
    return fetchPage<HqDecision>(
      cacheKey: 'records:decisions',
      fetchLive: () => service.select(
        'pgos_hq_decisions',
        columns: _decisionColumns,
        orderBy: 'created_at',
        from: 0,
        to: 49,
      ),
      fromJson: HqDecision.fromJson,
      hasMore: false,
      from: 0,
      to: 49,
      forceRefresh: forceRefresh,
    );
  }

  @override
  Future<HqDecision?> decision(String id) async {
    // أخطاء الخدمة AppError جاهزة من SupabaseService نفسه.
    final row = await service.selectOne(
      'pgos_hq_decisions',
      columns: _decisionColumns,
      filters: <String, Object?>{'id': id},
    );
    return row == null ? null : HqDecision.fromJson(row);
  }

  @override
  Future<CachedPage<PgosRelease>> releases({bool forceRefresh = false}) {
    return fetchPage<PgosRelease>(
      cacheKey: 'records:releases',
      fetchLive: () => service.select(
        'pgos_releases',
        columns: _releaseColumns,
        orderBy: 'released_at',
        from: 0,
        to: 49,
      ),
      fromJson: PgosRelease.fromJson,
      hasMore: false,
      from: 0,
      to: 49,
      forceRefresh: forceRefresh,
    );
  }

  @override
  Future<CachedPage<ChecklistItem>> checklist({bool forceRefresh = false}) {
    return fetchPage<ChecklistItem>(
      cacheKey: 'records:checklist',
      // نفس ترتيب الويب الحي: check_number تصاعدي.
      fetchLive: () => service.select(
        'pgos_checklist_items',
        columns: _checklistColumns,
        orderBy: 'check_number',
        ascending: true,
        from: 0,
        to: 99,
      ),
      fromJson: ChecklistItem.fromJson,
      hasMore: false,
      from: 0,
      to: 99,
      forceRefresh: forceRefresh,
    );
  }

  @override
  Future<CachedPage<PgosRecord>> records({bool forceRefresh = false}) {
    return fetchPage<PgosRecord>(
      cacheKey: 'records:records',
      fetchLive: () => service.select(
        'pgos_records',
        columns: _recordColumns,
        orderBy: 'created_at',
        from: 0,
        to: 49,
      ),
      fromJson: PgosRecord.fromJson,
      hasMore: false,
      from: 0,
      to: 49,
      forceRefresh: forceRefresh,
    );
  }

  @override
  Future<CachedPage<LedgerEntry>> ledger({bool forceRefresh = false}) {
    return fetchPage<LedgerEntry>(
      cacheKey: 'records:ledger',
      fetchLive: () => service.select(
        'pgos_ledger',
        columns: _ledgerColumns,
        orderBy: 'seq',
        ascending: true,
        from: 0,
        to: 999,
      ),
      fromJson: LedgerEntry.fromJson,
      hasMore: false,
      from: 0,
      to: 999,
      forceRefresh: forceRefresh,
    );
  }

  @override
  Future<CachedPage<Sprint>> sprints({bool forceRefresh = false}) {
    return fetchPage<Sprint>(
      cacheKey: 'records:sprints',
      fetchLive: () => service.select(
        'pgos_sprints',
        columns: _sprintColumns,
        orderBy: 'created_at',
        from: 0,
        to: 49,
      ),
      fromJson: Sprint.fromJson,
      hasMore: false,
      from: 0,
      to: 49,
      forceRefresh: forceRefresh,
    );
  }

  @override
  Future<CachedPage<SprintItem>> sprintItems(
    String sprintId, {
    bool forceRefresh = false,
  }) {
    return fetchPage<SprintItem>(
      cacheKey: 'records:sprint_items:$sprintId',
      fetchLive: () => service.select(
        'pgos_sprint_items',
        columns: _sprintItemColumns,
        filters: <String, Object?>{'sprint_id': sprintId},
        orderBy: 'sort_order',
        ascending: true,
        from: 0,
        to: 99,
      ),
      fromJson: SprintItem.fromJson,
      hasMore: false,
      from: 0,
      to: 99,
      forceRefresh: forceRefresh,
    );
  }
}
