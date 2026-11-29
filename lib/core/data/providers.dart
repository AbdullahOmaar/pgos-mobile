import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pgos/core/data/app_database.dart';
import 'package:pgos/core/data/local_cache_service.dart';
import 'package:pgos/core/data/secure_storage_service.dart';
import 'package:pgos/core/data/supabase_service.dart';
import 'package:pgos/features/actions/data/actions_availability.dart';
import 'package:pgos/features/actions/data/actions_repository.dart';
import 'package:pgos/features/dashboard/data/dashboard_repository.dart';
import 'package:pgos/features/environments/data/environments_repository.dart';
import 'package:pgos/features/issues/data/issues_repository.dart';
import 'package:pgos/features/lifecycle/data/lifecycle_repository.dart';
import 'package:pgos/features/notifications/data/live_update_service.dart';
import 'package:pgos/features/notifications/data/notifications_repository.dart';
import 'package:pgos/features/org/data/org_repository.dart';
import 'package:pgos/features/projects/data/projects_repository.dart';
import 'package:pgos/features/records/data/records_repository.dart';
import 'package:pgos/features/settings/data/devices_repository.dart';
import 'package:pgos/features/testing/data/testing_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// ربط DI المركزي — الريبو هو الـSSOT؛ الشاشات تستهلك الريبو من هنا فقط.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  throw UnimplementedError(
    'يُبنى AppDatabase عند الإقلاع في main() (openOnDevice) ويُمرَّر بـ override.',
  );
});

final localCacheServiceProvider = Provider<LocalCacheService>((ref) {
  return LocalCacheService(ref.watch(appDatabaseProvider));
});

final secureStorageServiceProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

final supabaseServiceProvider = Provider<SupabaseService>((ref) {
  return SupabaseServiceImpl(Supabase.instance.client);
});

final projectsRepositoryProvider = Provider<ProjectsRepository>((ref) {
  return SupabaseProjectsRepository(
    ref.watch(supabaseServiceProvider),
    ref.watch(localCacheServiceProvider),
  );
});

final issuesRepositoryProvider = Provider<IssuesRepository>((ref) {
  return SupabaseIssuesRepository(
    ref.watch(supabaseServiceProvider),
    ref.watch(localCacheServiceProvider),
  );
});

final lifecycleRepositoryProvider = Provider<LifecycleRepository>((ref) {
  return SupabaseLifecycleRepository(
    ref.watch(supabaseServiceProvider),
    ref.watch(localCacheServiceProvider),
  );
});

final environmentsRepositoryProvider = Provider<EnvironmentsRepository>((ref) {
  return SupabaseEnvironmentsRepository(
    ref.watch(supabaseServiceProvider),
    ref.watch(localCacheServiceProvider),
  );
});

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return SupabaseDashboardRepository(
    ref.watch(supabaseServiceProvider),
    ref.watch(localCacheServiceProvider),
  );
});

final testingRepositoryProvider = Provider<TestingRepository>((ref) {
  return SupabaseTestingRepository(
    ref.watch(supabaseServiceProvider),
    ref.watch(localCacheServiceProvider),
  );
});

/// أفعال فيز 2 (P2-T2): الريبو مسجل وجاهز، لكن الواجهة لا تستدعيه
/// طول ما التوفر false — الـRPCs مش منشورة خادميًا بعد (تحقق حي
/// 2026-11-29: الدالة الوحيدة pgos_owner_uid).
final actionsRepositoryProvider = Provider<ActionsRepository>((ref) {
  return RpcActionsRepository(ref.watch(supabaseServiceProvider));
});

final actionsAvailabilityProvider = Provider<ActionsAvailability>((ref) {
  return const ActionsAvailability();
});

final notificationsRepositoryProvider =
    Provider<NotificationsRepository>((ref) {
  return SupabaseNotificationsRepository(
    ref.watch(supabaseServiceProvider),
    ref.watch(localCacheServiceProvider),
  );
});

final orgRepositoryProvider = Provider<OrgRepository>((ref) {
  return SupabaseOrgRepository(
    ref.watch(supabaseServiceProvider),
    ref.watch(localCacheServiceProvider),
  );
});

final recordsRepositoryProvider = Provider<RecordsRepository>((ref) {
  return SupabaseRecordsRepository(
    ref.watch(supabaseServiceProvider),
    ref.watch(localCacheServiceProvider),
  );
});

/// الأجهزة المسجلة (P2-T5) — قراءة فقط لشاشة الإعدادات.
final devicesRepositoryProvider = Provider<DevicesRepository>((ref) {
  return SupabaseDevicesRepository(
    ref.watch(supabaseServiceProvider),
    ref.watch(localCacheServiceProvider),
  );
});

/// خدمة التحديث الحي (P2-T3) — بتتبني بس ولا بتشتغل إلا لما المفعّل
/// (في notifications_providers) ينادي start؛ القشرة بتفعّلها عند توفر
/// الإعدادات فقط، فالاختبارات بلا مؤقّتات ولا اشتراكات حقيقية.
final liveUpdateServiceProvider = Provider<LiveUpdateService>((ref) {
  return SupabaseLiveUpdateService(ref.watch(supabaseServiceProvider));
});
