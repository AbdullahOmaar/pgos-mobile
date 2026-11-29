import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/features/records/data/records_repository.dart';
import 'package:pgos/features/records/domain/models/records.dart';

/// وهمي للاختبارات — قوالب متماسكة بشكل الصفوف الحقيقية (الأعداد أصغر
/// من الحي: الحي قرارات 20 / إصدارات 9 / فحص 45 / سبرنت 1 ببنود 8).
/// السجلات والدفتر بيجوا فاضيين افتراضيًا زي الحي بالظبط (الفراغ
/// المصمم هو الحالة الطبيعية) — والاختبارات تمرر قوالبها عند الحاجة.
class FakeRecordsRepository implements RecordsRepository {
  FakeRecordsRepository({
    List<HqDecision>? decisions,
    List<PgosRelease>? releases,
    List<ChecklistItem>? checklist,
    List<PgosRecord>? records,
    List<LedgerEntry>? ledger,
    List<Sprint>? sprints,
    Map<String, List<SprintItem>>? sprintItems,
  })  : _decisions = decisions ?? _defaultDecisions,
        _releases = releases ?? _defaultReleases,
        _checklist = checklist ?? _defaultChecklist,
        _records = records ?? const <PgosRecord>[],
        _ledger = ledger ?? const <LedgerEntry>[],
        _sprints = sprints ?? _defaultSprints,
        _sprintItems = sprintItems ?? _defaultSprintItems;

  final List<HqDecision> _decisions;
  final List<PgosRelease> _releases;
  final List<ChecklistItem> _checklist;
  final List<PgosRecord> _records;
  final List<LedgerEntry> _ledger;
  final List<Sprint> _sprints;
  final Map<String, List<SprintItem>> _sprintItems;

  static final DateTime _t = DateTime.utc(2026, 11, 29);

  static final List<HqDecision> _defaultDecisions = <HqDecision>[
    HqDecision(
      id: 'dec-1',
      heading: 'اعتماد خطة فيز 2 لتطبيق اوس',
      body: 'فيز 2 تبدأ فورًا بنفس شروط فيز 1، وبوابة خروج فيز 1 تتأجل لبعدها.',
      category: 'خطة',
      effectiveDate: '2026-11-29',
      source: 'المالك',
      rationale: 'تسريع التسليم بلا توقف عند بوابات وسيطة',
      createdAt: _t,
      updatedAt: _t,
    ),
    HqDecision(
      id: 'dec-2',
      heading: 'الدمج والإقفال خطوة واحدة',
      body: 'لا بند يُقفل إلا بدليل دمج (PR + كوميت) في نفس الخطوة.',
      category: 'جودة',
      effectiveDate: '2026-11-28',
      source: 'المالك',
      createdAt: DateTime.utc(2026, 11, 28),
      updatedAt: DateTime.utc(2026, 11, 28),
    ),
    HqDecision(
      id: 'dec-3',
      heading: 'اوس لا يعتمد على Linear في العرض',
      body: 'قاعدة البيانات هي مصدر القراءة الوحيد في كل الشاشات.',
      category: 'معمارية',
      effectiveDate: '2026-11-23',
      source: 'المالك',
      createdAt: DateTime.utc(2026, 11, 23),
      updatedAt: DateTime.utc(2026, 11, 23),
    ),
  ];

  static final List<PgosRelease> _defaultReleases = <PgosRelease>[
    PgosRelease(
      id: 'rel-1',
      name: 'مستر 1.17.0',
      projectId: 'P-3A-5',
      status: 'منشور',
      releasedAt: DateTime.utc(2026, 11, 24),
      description: 'إغلاق فيز 1',
      createdAt: _t,
      updatedAt: _t,
    ),
    PgosRelease(
      id: 'rel-2',
      name: 'اوس — لقطة المؤشرات الأسبوعية',
      projectId: 'P-3A-4',
      status: 'منشور',
      releasedAt: DateTime.utc(2026, 11, 29),
      createdAt: _t,
      updatedAt: _t,
    ),
  ];

  static final List<ChecklistItem> _defaultChecklist = <ChecklistItem>[
    ChecklistItem(
      id: 1,
      checkNumber: 1,
      category: 'الأمان',
      title: 'RLS مفعّل على كل الجداول',
      howToVerify: 'فحص pg_class لكل الجداول',
      teacherStatus: 'done',
      teacherEvidence: 'مهاجرة 000006',
      nounouStatus: 'done',
      pgosStatus: 'partial',
      aibaStatus: 'not_started',
      createdAt: _t,
      updatedAt: _t,
    ),
    ChecklistItem(
      id: 2,
      checkNumber: 2,
      category: 'النشر',
      title: 'سطر الإصدار ظاهر في التطبيق والسبلاش',
      howToVerify: 'فتح التطبيق وقراءة السطر',
      teacherStatus: 'done',
      nounouStatus: 'partial',
      pgosStatus: 'not_evaluated',
      aibaStatus: 'na',
      createdAt: _t,
      updatedAt: _t,
    ),
    ChecklistItem(
      id: 3,
      checkNumber: 3,
      category: 'الاختبار',
      title: 'حزمة authz حية خضراء',
      teacherStatus: 'done',
      nounouStatus: 'done',
      pgosStatus: 'done',
      aibaStatus: 'not_started',
      createdAt: _t,
      updatedAt: _t,
    ),
  ];

  static final List<Sprint> _defaultSprints = <Sprint>[
    Sprint(
      id: 's1',
      title: 'سبرنت الإطلاق',
      points: 13,
      rangeText: '2026-11-23 ← 2026-11-29',
      projects: <String>['P-3A-5'],
      createdAt: _t,
      updatedAt: _t,
    ),
  ];

  static const Map<String, List<SprintItem>> _defaultSprintItems =
      <String, List<SprintItem>>{
    's1': <SprintItem>[
      SprintItem(sprintId: 's1', issueIdentifier: '3A-944', sortOrder: 0),
      SprintItem(sprintId: 's1', issueIdentifier: '3A-948', sortOrder: 1),
      SprintItem(sprintId: 's1', issueIdentifier: '3A-957', sortOrder: 2),
    ],
  };

  CachedPage<T> _page<T>(List<T> items) {
    return CachedPage<T>(
      items: List<T>.from(items),
      state: items.isEmpty ? CacheState.empty : CacheState.fresh,
      source: DataSource.live,
    );
  }

  @override
  Future<CachedPage<HqDecision>> decisions({
    bool forceRefresh = false,
  }) async =>
      _page(_decisions);

  @override
  Future<HqDecision?> decision(String id) async {
    for (final decision in _decisions) {
      if (decision.id == id) return decision;
    }
    return null;
  }

  @override
  Future<CachedPage<PgosRelease>> releases({
    bool forceRefresh = false,
  }) async =>
      _page(_releases);

  @override
  Future<CachedPage<ChecklistItem>> checklist({
    bool forceRefresh = false,
  }) async =>
      _page(_checklist);

  @override
  Future<CachedPage<PgosRecord>> records({
    bool forceRefresh = false,
  }) async =>
      _page(_records);

  @override
  Future<CachedPage<LedgerEntry>> ledger({
    bool forceRefresh = false,
  }) async =>
      _page(_ledger);

  @override
  Future<CachedPage<Sprint>> sprints({bool forceRefresh = false}) async =>
      _page(_sprints);

  @override
  Future<CachedPage<SprintItem>> sprintItems(
    String sprintId, {
    bool forceRefresh = false,
  }) async =>
      _page(_sprintItems[sprintId] ?? const <SprintItem>[]);
}
