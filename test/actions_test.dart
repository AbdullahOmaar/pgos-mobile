import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pgos/core/data/providers.dart';
import 'package:pgos/core/data/supabase_service.dart';
import 'package:pgos/core/error/app_error.dart';
import 'package:pgos/core/error/supabase_error_mapper.dart';
import 'package:pgos/features/actions/data/actions_availability.dart';
import 'package:pgos/features/actions/data/actions_repository.dart';
import 'package:pgos/features/dashboard/ui/home_view.dart';
import 'package:pgos/features/issues/domain/models/issue.dart';
import 'package:pgos/features/issues/ui/issue_detail_view.dart';
import 'package:pgos/features/testing/domain/models/testing.dart';
import 'package:pgos/features/testing/ui/test_case_detail_view.dart';
import 'package:pgos/features/testing/ui/test_defect_detail_view.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'screen_helpers.dart';

/// خدمة وهمية تسجّل نداءات RPC — بقية الواجهة ترمي خطأ شبكة.
class RecordingSupabaseService implements SupabaseService {
  RecordingSupabaseService({
    this.results = const <String, Map<String, dynamic>>{},
    this.failure,
  });

  final Map<String, Map<String, dynamic>> results;
  final Object? failure;
  final List<({String function, Map<String, dynamic>? params})> rpcCalls =
      <({String function, Map<String, dynamic>? params})>[];

  @override
  String? get currentUserId => 'owner-uid';

  @override
  Future<Map<String, dynamic>> rpc(
    String function, {
    Map<String, dynamic>? params,
  }) async {
    rpcCalls.add((function: function, params: params));
    if (failure != null) throw failure!;
    return results[function] ?? <String, dynamic>{};
  }

  @override
  Future<List<Map<String, dynamic>>> select(
    String table, {
    required String columns,
    Map<String, Object?> filters = const <String, Object?>{},
    String? ilikeColumn,
    String? ilikeQuery,
    String? orderBy,
    bool ascending = false,
    int? from,
    int? to,
  }) async {
    throw AppError.network();
  }

  @override
  Future<Map<String, dynamic>?> selectOne(
    String table, {
    required String columns,
    Map<String, Object?> filters = const <String, Object?>{},
  }) async {
    throw AppError.network();
  }

  @override
  Future<int> count(
    String table, {
    Map<String, Object?> filters = const <String, Object?>{},
  }) async {
    throw AppError.network();
  }

  @override
  Stream<List<Map<String, dynamic>>> stream(
    String table, {
    required String columns,
    required String primaryKey,
    Map<String, Object?> filters = const <String, Object?>{},
  }) {
    return Stream<List<Map<String, dynamic>>>.error(AppError.network());
  }

  @override
  Stream<String> tableChanges(List<String> tables) {
    return const Stream<String>.empty();
  }
}

Map<String, dynamic> issueRowJson({String statusType = 'started'}) {
  return <String, dynamic>{
    'id': 'id-3A-944',
    'identifier': '3A-944',
    'title': 'بند 3A-944',
    'description': null,
    'status_name': 'In Progress',
    'status_type': statusType,
    'priority_value': 2,
    'due_date': null,
    'url': null,
    'project_id': null,
    'project_linear_id': null,
    'assignee_id': null,
    'assignee_name': null,
    'labels': <dynamic>[],
    'completed_at': null,
    'updated_at': '2026-11-29T00:00:00Z',
    'created_at': '2026-11-26T00:00:00Z',
  };
}

Map<String, dynamic> defectRowJson() {
  return <String, dynamic>{
    'id': 'MR-D01',
    'project_ref': 'P-3A-5',
    'project_name': 'مستر',
    'case_id': 'MR-AUTH-001',
    'title': 'عيب تجريبي',
    'severity': 'high',
    'status': 'fixed',
    'source': 'e2e',
    'evidence_url': 'https://example.com/pr/1',
    'opened_at': '2026-11-28',
    'closed_at': '2026-11-29',
    'note': null,
    'created_at': '2026-11-28T00:00:00Z',
    'updated_at': '2026-11-29T00:00:00Z',
  };
}

Map<String, dynamic> resultRowJson() {
  return <String, dynamic>{
    'id': 'res-1',
    'run_id': 'run-1',
    'case_id': 'MR-AUTH-001',
    'result': 'fail',
    'evidence_url': null,
    'note': 'ملحوظة',
    'created_at': '2026-11-29T00:00:00Z',
    'tester_id': null,
  };
}

void main() {
  group('RpcActionsRepository — أسماء الـRPCs والباراميترات', () {
    test('changeIssueStatus → pgos_change_issue_status', () async {
      final service = RecordingSupabaseService(
        results: <String, Map<String, dynamic>>{
          'pgos_change_issue_status': issueRowJson(),
        },
      );
      final repo = RpcActionsRepository(service);
      final issue =
          await repo.changeIssueStatus('3A-944', IssueStatusType.started);
      expect(issue.identifier, '3A-944');
      expect(issue.statusType, IssueStatusType.started);
      expect(service.rpcCalls, hasLength(1));
      expect(
        service.rpcCalls.single.function,
        'pgos_change_issue_status',
      );
      expect(service.rpcCalls.single.params, <String, dynamic>{
        'p_identifier': '3A-944',
        'p_status': 'started',
      });
    });

    test('recordTestResult → pgos_record_test_result', () async {
      final service = RecordingSupabaseService(
        results: <String, Map<String, dynamic>>{
          'pgos_record_test_result': resultRowJson(),
        },
      );
      final repo = RpcActionsRepository(service);
      final result = await repo.recordTestResult(
        'run-1',
        'MR-AUTH-001',
        TestResultKind.fail,
        note: 'ملحوظة',
      );
      expect(result.id, 'res-1');
      expect(result.result, TestResultKind.fail);
      expect(service.rpcCalls.single.function, 'pgos_record_test_result');
      expect(service.rpcCalls.single.params, <String, dynamic>{
        'p_run_id': 'run-1',
        'p_case_id': 'MR-AUTH-001',
        'p_result': 'fail',
        'p_evidence_url': null,
        'p_note': 'ملحوظة',
      });
    });

    test('closeDefect → pgos_close_defect بدليل دمج إلزامي', () async {
      final service = RecordingSupabaseService(
        results: <String, Map<String, dynamic>>{
          'pgos_close_defect': defectRowJson(),
        },
      );
      final repo = RpcActionsRepository(service);
      final defect = await repo.closeDefect(
        'MR-D01',
        prNumber: 131,
        mergeCommit: 'abc1234',
      );
      expect(defect.id, 'MR-D01');
      expect(defect.status, DefectStatus.fixed);
      expect(service.rpcCalls.single.function, 'pgos_close_defect');
      expect(service.rpcCalls.single.params, <String, dynamic>{
        'p_defect_id': 'MR-D01',
        'p_pr_number': 131,
        'p_merge_commit': 'abc1234',
      });
    });

    test('resolveGuardAlert → pgos_resolve_guard_alert', () async {
      final service = RecordingSupabaseService();
      final repo = RpcActionsRepository(service);
      await repo.resolveGuardAlert('alert-1');
      expect(service.rpcCalls.single.function, 'pgos_resolve_guard_alert');
      expect(service.rpcCalls.single.params, <String, dynamic>{
        'p_alert_id': 'alert-1',
      });
    });

    test('غياب الدالة خادميًا → AppError «غير متاح» يمر كما هو', () async {
      final service =
          RecordingSupabaseService(failure: AppError.notAvailable());
      final repo = RpcActionsRepository(service);
      await expectLater(
        repo.closeDefect('MR-D01', prNumber: 1, mergeCommit: 'x'),
        throwsA(
          isA<AppError>()
              .having((e) => e.kind, 'kind', AppErrorKind.unavailable)
              .having((e) => e.arbKey, 'arbKey', 'actions_not_available'),
        ),
      );
    });
  });

  group('mapSupabaseError — غياب الدالة = غير متاح لا خطأ خام', () {
    test('PGRST202 (PostgREST) → unavailable', () {
      final error = mapSupabaseError(
        const PostgrestException(
          message: 'Could not find the function',
          code: 'PGRST202',
        ),
      );
      expect(error.kind, AppErrorKind.unavailable);
      expect(error.arbKey, 'actions_not_available');
    });

    test('42883 (Postgres) → unavailable', () {
      final error = mapSupabaseError(
        const PostgrestException(message: 'undefined function', code: '42883'),
      );
      expect(error.kind, AppErrorKind.unavailable);
    });
  });

  group('ActionsAvailability — بوابة P2-T2', () {
    test('الأفعال الأربعة غير متوفرة (صفر RPCs منشورة — تحقق حي)', () {
      const availability = ActionsAvailability();
      expect(availability.changeIssueStatus, isFalse);
      expect(availability.recordTestResult, isFalse);
      expect(availability.closeDefect, isFalse);
      expect(availability.resolveGuardAlert, isFalse);
    });

    test('البروفايدر المشحون يرجع نفس الحالة المغلقة', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final availability = container.read(actionsAvailabilityProvider);
      expect(availability.changeIssueStatus, isFalse);
      expect(availability.recordTestResult, isFalse);
      expect(availability.closeDefect, isFalse);
      expect(availability.resolveGuardAlert, isFalse);
    });
  });

  group('نقاط الدخول — «قريبًا» مصممة وزر معطّل فعليًا', () {
    testWidgets('تفاصيل بند: تغيير الحالة', (WidgetTester tester) async {
      await pumpScreen(tester, const IssueDetailView(identifier: '3A-944'));
      expect(find.text('تغيير حالة البند'), findsOneWidget);
      expect(find.text('قريبًا'), findsOneWidget);
      final button = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'تغيير حالة البند'),
      );
      expect(button.onPressed, isNull);
      expect(tester.takeException(), isNull);
    });

    testWidgets('تفاصيل عيب: إقفال العيب + ملحوظة دليل الدمج',
        (WidgetTester tester) async {
      await pumpScreen(
        tester,
        const TestDefectDetailView(defectId: 'MR-D01'),
      );
      expect(find.text('إقفال العيب'), findsOneWidget);
      expect(
        find.text(
          'الإقفال يتطلب دليل دمج إلزاميًا: رقم الـPR وكوميت الدمج في نفس الخطوة',
        ),
        findsOneWidget,
      );
      expect(find.text('قريبًا'), findsOneWidget);
      final button = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'إقفال العيب'),
      );
      expect(button.onPressed, isNull);
      expect(tester.takeException(), isNull);
    });

    testWidgets('تفاصيل حالة: تسجيل نتيجة', (WidgetTester tester) async {
      await pumpScreen(
        tester,
        const TestCaseDetailView(caseId: 'MR-AUTH-001'),
      );
      expect(find.text('تسجيل نتيجة اختبار'), findsOneWidget);
      expect(find.text('قريبًا'), findsOneWidget);
      final button = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'تسجيل نتيجة اختبار'),
      );
      expect(button.onPressed, isNull);
      expect(tester.takeException(), isNull);
    });

    testWidgets('الرئيسية: حل تنبيه الحارس مع تنبيه وهمي',
        (WidgetTester tester) async {
      await pumpScreen(tester, const HomeView());
      expect(find.text('حل التنبيه'), findsOneWidget);
      expect(find.text('قريبًا'), findsOneWidget);
      final button = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'حل التنبيه'),
      );
      expect(button.onPressed, isNull);
      expect(tester.takeException(), isNull);
    });
  });
}
