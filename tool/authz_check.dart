import 'dart:convert';
import 'dart:io';

/// حزمة التفويض الحية (P1-T5) — تُشغَّل يدويًا لا في check.sh:
///   SUPABASE_URL=... SUPABASE_ANON_KEY=... \
///   AUTHZ_EMAIL=pgos-authz-<ts>@example.com AUTHZ_PASSWORD=<عشوائي> \
///   dart run tool/authz_check.dart
///
/// تقسيم التشغيلة (قرار مدير — مهلة الـ600ث): AUTHZ_FROM/AUTHZ_TO
/// (1-based ضمن ترتيب _displayedTables) — الافتراضي الكل (1–32).
/// التشغيلة المقسومة المعتادة: 1–16 ثم 17–32 بنفس المستخدم المؤقت
/// (يُنشأ في الأولى ويُحذف بعد التانية بالقراءة الراجعة).
///
/// تنشئ حسابًا مؤقتًا غير-مالك (التسجيل مفتوح في مشروع الديمو)،
/// تسجّل دخوله، وتتحقق أن كل جدول معروض في التطبيق يرجع صفر صفوف،
/// وأن anon بلا جلسة يُرفَض (401)، وأن `pgos_owner_uid()` ≠ المستخدم.
/// لا أسرار في الكود — كل شيء من متغيرات البيئة. بعد التشغيل يُحذف
/// المستخدم المؤقت عبر Management API (supabase_api.py).
///
/// ملحوظة تقنية: HTTP خام (dart:io) لا عميل supabase — عميل Dart
/// يفشل في هذه البيئة عند signup بـ «Null check operator» (الوكيل
/// الخارجي يرجّع جسمًا لا يفهمه محلّل العميل)، بينما نفس النداء
/// بـ curl ينجح ويرجع جلسة كاملة — فالخلل بيئي لا في التطبيق
/// (دخول GoTrue على الهاتف/الويب متحقق منه أصلًا في G1).
/// (الجدول، عمود موجود فيه) — الأعمدة حرفية من المهاجرات؛ 5 جداول
/// بلا عمود `id` (مفاتيح مركّبة) فتُفحص بأول أعمدتها.
const Map<String, String> _displayedTables = <String, String>{
  'pgos_projects': 'id',
  'pgos_issues': 'id',
  'pgos_issue_events': 'id',
  'pgos_project_health': 'project_ref',
  'pgos_project_lifecycle': 'project_ref',
  'pgos_lifecycle_steps': 'step_key',
  'pgos_environments': 'id',
  'pgos_production_registry': 'project_ref',
  'pgos_guard_alerts': 'id',
  'pgos_sync_runs': 'id',
  'pgos_test_cases': 'id',
  'pgos_test_runs': 'id',
  'pgos_test_results': 'id',
  'pgos_defects': 'id',
  'pgos_testers': 'id',
  'pgos_notifications': 'id',
  'pgos_notification_reads': 'device_id',
  'pgos_org_departments': 'id',
  'pgos_org_employees': 'id',
  'pgos_departments': 'id',
  'pgos_employees': 'id',
  'pgos_office_rooms': 'id',
  'pgos_hq_decisions': 'id',
  'pgos_releases': 'id',
  'pgos_records': 'id',
  'pgos_ledger': 'id',
  'pgos_checklist_items': 'id',
  'pgos_sprints': 'id',
  'pgos_sprint_items': 'sprint_id',
  'pgos_settings': 'key',
  'pgos_devices': 'id',
  'pgos_time_entries': 'id',
};

class _Http {
  _Http(this.base, this.apiKey);

  final String base;
  final String apiKey;

  /// نداء مع إعادة محاولة على أخطاء الوكيل الخارجي العابرة (504/502
  /// وانقطاع الاتصال) — الخادم نفسه بطيء من هذه البيئة (نداء واحد
  /// ناجح أخذ 31 ثانية عبر curl).
  Future<(int, String)> call(
    String method,
    String path, {
    String? bearer,
    Object? body,
  }) async {
    Object? lastError;
    for (var attempt = 0; attempt < 3; attempt++) {
      if (attempt > 0) {
        await Future<void>.delayed(Duration(seconds: 5 * attempt));
      }
      try {
        final result = await _callOnce(method, path, bearer: bearer, body: body);
        if (result.$1 < 500) return result;
        lastError = 'HTTP ${result.$1}: ${result.$2}';
      } catch (e) {
        lastError = e;
      }
    }
    throw Exception('فشل النداء بعد 3 محاولات: $lastError');
  }

  Future<(int, String)> _callOnce(
    String method,
    String path, {
    String? bearer,
    Object? body,
  }) async {
    final client = HttpClient();
    client.connectionTimeout = const Duration(seconds: 60);
    try {
      final request = await client.openUrl(
        method,
        Uri.parse('$base$path'),
      );
      request.headers.set('apikey', apiKey);
      request.headers.set('Content-Type', 'application/json');
      if (bearer != null) {
        request.headers.set('Authorization', 'Bearer $bearer');
      }
      if (body != null) {
        request.write(jsonEncode(body));
      }
      final response =
          await request.close().timeout(const Duration(seconds: 60));
      final text = await response.transform(utf8.decoder).join();
      return (response.statusCode, text);
    } finally {
      client.close(force: true);
    }
  }
}

Future<Map<String, dynamic>?> _signIn(
  _Http http,
  String email,
  String password,
) async {
  try {
    final (status, body) = await http.call(
      'POST',
      '/auth/v1/token?grant_type=password',
      body: <String, String>{'email': email, 'password': password},
    );
    if (status != 200) return null;
    return jsonDecode(body) as Map<String, dynamic>;
  } catch (_) {
    return null;
  }
}

Future<void> main() async {
  final url = Platform.environment['SUPABASE_URL'];
  final anonKey = Platform.environment['SUPABASE_ANON_KEY'];
  final email = Platform.environment['AUTHZ_EMAIL'];
  final password = Platform.environment['AUTHZ_PASSWORD'];
  if (url == null ||
      url.isEmpty ||
      anonKey == null ||
      anonKey.isEmpty ||
      email == null ||
      email.isEmpty ||
      password == null ||
      password.isEmpty) {
    stderr.writeln(
      'authz_check: SUPABASE_URL و SUPABASE_ANON_KEY و AUTHZ_EMAIL و '
      'AUTHZ_PASSWORD مطلوبة من البيئة.',
    );
    exit(2);
  }

  final http = _Http(url, anonKey);
  var failures = 0;
  var skips = 0;

  // نطاق الجداول لهذه التشغيلة (1-based ضمن ترتيب _displayedTables).
  final from = int.tryParse(Platform.environment['AUTHZ_FROM'] ?? '') ?? 1;
  final to = int.tryParse(Platform.environment['AUTHZ_TO'] ?? '') ??
      _displayedTables.length;

  // 1) حساب مؤقت غير-مالك. لو التسجيل رجّع 504 بعد إنشاء المستخدم
  // فعلًا، الدخول بنفس البيانات ينجح — فالدخول هو البديل.
  Map<String, dynamic>? sessionJson;
  try {
    final (signUpStatus, signUpBody) = await http.call(
      'POST',
      '/auth/v1/signup',
      body: <String, String>{'email': email, 'password': password},
    );
    if (signUpStatus == 200) {
      sessionJson = jsonDecode(signUpBody) as Map<String, dynamic>;
    } else {
      stdout.writeln(
        'authz_check: التسجيل رجّع HTTP $signUpStatus — أجرب الدخول.',
      );
    }
  } catch (e) {
    stdout.writeln('authz_check: التسجيل فشل ($e) — أجرب الدخول.');
  }
  sessionJson ??= await _signIn(http, email, password);
  if (sessionJson == null) {
    stderr.writeln('authz_check: فشل إنشاء/دخول الحساب المؤقت.');
    exit(2);
  }
  final accessToken = sessionJson['access_token'] as String?;
  final userId =
      (sessionJson['user'] as Map<String, dynamic>?)?['id'] as String?;
  if (accessToken == null || userId == null) {
    stderr.writeln('authz_check: استجابة بلا جلسة — تحقق من autoconfirm.');
    exit(2);
  }
  stdout.writeln('authz_check: جلسة مؤقتة كمستخدم $userId');

  // 2) فحص المالك: pgos_owner_uid() ≠ المستخدم الحالي.
  final (rpcStatus, rpcBody) = await http.call(
    'POST',
    '/rest/v1/rpc/pgos_owner_uid',
    bearer: accessToken,
    body: <String, dynamic>{},
  );
  if (rpcStatus == 200) {
    final ownerUid = jsonDecode(rpcBody);
    if (ownerUid == userId) {
      stderr.writeln('FAIL: المستخدم المؤقت هو المالك — توقف.');
      failures++;
    } else {
      stdout.writeln('PASS: المستخدم المؤقت ليس المالك (owner_uid مختلف).');
    }
  } else {
    stdout.writeln('SKIP: pgos_owner_uid() غير قابلة للاستدعاء ($rpcStatus).');
    skips++;
  }

  // 3) كل جدول معروض = صفر صفوف لجلسة غير-مالك.
  var tableIndex = 0;
  for (final entry in _displayedTables.entries) {
    tableIndex++;
    if (tableIndex < from || tableIndex > to) continue;
    final table = entry.key;
    final column = entry.value;
    final (status, body) = await http.call(
      'GET',
      '/rest/v1/$table?select=$column&limit=1',
      bearer: accessToken,
    );
    if (status == 200) {
      final rows = jsonDecode(body) as List<dynamic>;
      if (rows.isEmpty) {
        stdout.writeln('PASS: $table = 0 صفوف');
      } else {
        stderr.writeln('FAIL: $table رجّع ${rows.length} صفًا لغير-مالك!');
        failures++;
      }
    } else if (status == 401 || body.contains('42501')) {
      stdout.writeln('PASS: $table مرفوض بالكامل (401/42501) — صفر صفوف');
    } else if (status == 404 || body.contains('PGRST205')) {
      stdout.writeln('SKIP: $table غير موجود في مشروع الديمو');
      skips++;
    } else {
      stderr.writeln('FAIL: $table — HTTP $status: $body');
      failures++;
    }
  }

  // 4) anon بلا جلسة يُرفَض.
  final (anonStatus, _) = await http.call(
    'GET',
    '/rest/v1/pgos_projects?select=id&limit=1',
  );
  if (anonStatus == 401) {
    stdout.writeln('PASS: anon مرفوض بلا جلسة (401).');
  } else {
    stderr.writeln('FAIL: anon رجّع HTTP $anonStatus بلا جلسة!');
    failures++;
  }

  stdout.writeln(
    'authz_check: انتهى (جداول $from–$to) — فشل=$failures، متخطّى=$skips، '
    'المستخدم المؤقت=$userId (يُحذف عبر Management API).',
  );
  exit(failures == 0 ? 0 : 1);
}
