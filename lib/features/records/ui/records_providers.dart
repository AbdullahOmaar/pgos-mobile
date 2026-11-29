import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/core/data/providers.dart';
import 'package:pgos/features/records/domain/models/records.dart';

/// بروفايدرات أقسام السجل — قسم لكل بروفايدر عشان فشل قسم لا يفرّغ
/// باقي الشاشة (لا سطح ناقص صامت: كل قسم له خطأه وإعادة محاولته).
final decisionsProvider = FutureProvider<CachedPage<HqDecision>>((ref) async {
  return ref.watch(recordsRepositoryProvider).decisions();
});

final decisionDetailProvider =
    FutureProvider.family<HqDecision?, String>((ref, id) async {
  return ref.watch(recordsRepositoryProvider).decision(id);
});

final releasesProvider = FutureProvider<CachedPage<PgosRelease>>((ref) async {
  return ref.watch(recordsRepositoryProvider).releases();
});

final checklistProvider =
    FutureProvider<CachedPage<ChecklistItem>>((ref) async {
  return ref.watch(recordsRepositoryProvider).checklist();
});

final companyRecordsProvider =
    FutureProvider<CachedPage<PgosRecord>>((ref) async {
  return ref.watch(recordsRepositoryProvider).records();
});

final ledgerProvider = FutureProvider<CachedPage<LedgerEntry>>((ref) async {
  return ref.watch(recordsRepositoryProvider).ledger();
});

/// نتيجة فحص ترابط الدفتر — مشتقة من صفحة الدفتر (null قبل التحميل).
final ledgerChainProvider = Provider<LedgerChainResult?>((ref) {
  final page = ref.watch(ledgerProvider).valueOrNull;
  return page == null ? null : verifyLedgerLinkage(page.items);
});

final sprintsProvider = FutureProvider<CachedPage<Sprint>>((ref) async {
  return ref.watch(recordsRepositoryProvider).sprints();
});

final sprintItemsProvider =
    FutureProvider.family<CachedPage<SprintItem>, String>(
  (ref, sprintId) async {
    return ref.watch(recordsRepositoryProvider).sprintItems(sprintId);
  },
);
