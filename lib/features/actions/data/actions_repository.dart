import 'package:pgos/core/data/supabase_service.dart';
import 'package:pgos/features/issues/domain/models/issue.dart';
import 'package:pgos/features/testing/domain/models/testing.dart';

/// أفعال فيز 2 المعتمدة — عقود v1 (§6، واجهات محجوزة).
/// RPCs ذرّية فقط — لا كتابة جدول مباشرة من العميل أبدًا.
/// حالة خادمية موثقة (تحقق حي بـpg_proc، 2026-11-29): الدالة الوحيدة
/// باسم pgos_ هي `pgos_owner_uid()` — الـRPCs الأربعة تحت مش منشورة بعد،
/// فأي نداء لها يرجع PGRST202 ويتحول في `mapSupabaseError` إلى
/// `AppError.notAvailable()` (حالة «قريبًا» مصممة — لا خطأ خام).
/// الواجهة لا تستدعي هذا الريبو طول ما التوفر false في
/// `ActionsAvailability` — الطبقة جاهزة للتشغيل يوم نشر الـRPCs.
abstract class ActionsRepository {
  Future<PgosIssue> changeIssueStatus(
    String identifier,
    IssueStatusType status,
  );

  Future<TestResult> recordTestResult(
    String runId,
    String caseId,
    TestResultKind result, {
    String? evidenceUrl,
    String? note,
  });

  /// إقفال عيب: دليل الدمج إلزامي في التوقيع نفسه — لا إقفال بلا
  /// (prNumber + mergeCommit) في نفس المعاملة (قاعدة المالك:
  /// الدمج والإقفال خطوة واحدة).
  Future<PgosDefect> closeDefect(
    String defectId, {
    required int prNumber,
    required String mergeCommit,
  });

  Future<void> resolveGuardAlert(String alertId);
}

class RpcActionsRepository implements ActionsRepository {
  RpcActionsRepository(this._service);

  final SupabaseService _service;

  // أسماء الباراميترات ببادئة p_ — اصطلاح كل دوال القاعدة الحالية.
  @override
  Future<PgosIssue> changeIssueStatus(
    String identifier,
    IssueStatusType status,
  ) async {
    final row = await _service.rpc(
      'pgos_change_issue_status',
      params: <String, dynamic>{
        'p_identifier': identifier,
        // أسماء الـenum مطابقة حرفيًا لقيم status_type في القاعدة.
        'p_status': status.name,
      },
    );
    return PgosIssue.fromJson(row);
  }

  @override
  Future<TestResult> recordTestResult(
    String runId,
    String caseId,
    TestResultKind result, {
    String? evidenceUrl,
    String? note,
  }) async {
    final row = await _service.rpc(
      'pgos_record_test_result',
      params: <String, dynamic>{
        'p_run_id': runId,
        'p_case_id': caseId,
        'p_result': result.dbValue,
        'p_evidence_url': evidenceUrl,
        'p_note': note,
      },
    );
    return TestResult.fromJson(row);
  }

  @override
  Future<PgosDefect> closeDefect(
    String defectId, {
    required int prNumber,
    required String mergeCommit,
  }) async {
    final row = await _service.rpc(
      'pgos_close_defect',
      params: <String, dynamic>{
        'p_defect_id': defectId,
        'p_pr_number': prNumber,
        'p_merge_commit': mergeCommit,
      },
    );
    return PgosDefect.fromJson(row);
  }

  @override
  Future<void> resolveGuardAlert(String alertId) async {
    await _service.rpc(
      'pgos_resolve_guard_alert',
      params: <String, dynamic>{'p_alert_id': alertId},
    );
  }
}
