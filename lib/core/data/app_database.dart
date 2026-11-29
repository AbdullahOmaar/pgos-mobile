import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

/// كاش قراءة محلي — عقود §3: كل صف مخزّن = JSON الصف الخادمي كاملًا (payload)
/// فتُعاد بناء الموديلات من نفس fromJson — لا نسخة ثانية من الحقول.
/// المفتاح = اسم الكاش (مثلًا `projects:list:0:50`) — صفحة واحدة = صف واحد.
class CacheEntries extends Table {
  TextColumn get cacheKey => text()();
  TextColumn get payload => text()();
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {cacheKey};
}

/// طابور أفعال الأوفلاين (فيز 2) — جدول محلي فقط، لا جدول خادم جديد.
/// payload = JSON النداء RPC (الدالة + المعاملات + دليل الدمج عند إقفال عيب).
class PendingActions extends Table {
  TextColumn get actionKey => text()();
  TextColumn get payload => text()();
  DateTimeColumn get queuedAt => dateTime()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
  BoolColumn get failed => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {actionKey};
}

@DriftDatabase(tables: [CacheEntries, PendingActions])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// قاعدة ذاكرة للاختبارات.
  factory AppDatabase.inMemory() => AppDatabase(NativeDatabase.memory());

  /// قاعدة الجهاز الفعلية (ملف في مجلد مستندات التطبيق).
  static Future<AppDatabase> openOnDevice() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'pgos_cache.sqlite'));
    return AppDatabase(NativeDatabase.createInBackground(file));
  }

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration =>
      MigrationStrategy(onCreate: (m) => m.createAll());
}
