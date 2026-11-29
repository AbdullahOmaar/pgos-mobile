import 'dart:convert';

import 'package:pgos/core/data/json_helpers.dart';

/// موديلات السجل — عقود v1 (§2-8).
/// الحقول حرفية من `pgos_hq_decisions` و`pgos_releases` و
/// `pgos_checklist_items` و`pgos_records` و`pgos_ledger` و
/// `pgos_sprints`/`pgos_sprint_items` (متحقق حيًا من
/// information_schema 2026-11-29) — لا حقل مخترع.
/// الحيتان: قرارات 20 / إصدارات 9 / فحص 45 / سجلات 0 / دفتر 0 /
/// سبرنتات 1 ببنود 8.

class HqDecision {
  const HqDecision({
    required this.id,
    required this.heading,
    required this.body,
    required this.createdAt,
    required this.updatedAt,
    this.category,
    this.effectiveDate,
    this.source,
    this.rationale,
  });

  factory HqDecision.fromJson(Map<String, dynamic> json) {
    return HqDecision(
      id: json['id'] as String,
      heading: json['heading'] as String,
      body: json['body'] as String,
      category: json['category'] as String?,
      // عمود date — ييجي نصًّا «yyyy-mm-dd» من PostgREST ويُعرض كما هو.
      effectiveDate: json['effective_date'] as String?,
      source: json['source'] as String?,
      rationale: json['rationale'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  final String id;
  final String heading;
  final String body;
  final String? category;
  final String? effectiveDate;
  final String? source;
  final String? rationale;
  final DateTime createdAt;
  final DateTime updatedAt;
}

/// إصدار — `pgos_releases` (اسم العقود Release؛ البادئة على نمط البيت).
class PgosRelease {
  const PgosRelease({
    required this.id,
    required this.name,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.projectId,
    this.releasedAt,
    this.description,
    this.metadata = const <String, dynamic>{},
  });

  factory PgosRelease.fromJson(Map<String, dynamic> json) {
    return PgosRelease(
      id: json['id'] as String,
      name: json['name'] as String,
      projectId: json['project_id'] as String?,
      status: json['status'] as String,
      releasedAt: json['released_at'] == null
          ? null
          : DateTime.parse(json['released_at'] as String),
      description: json['description'] as String?,
      metadata: json['metadata'] is Map<String, dynamic>
          ? json['metadata'] as Map<String, dynamic>
          : const <String, dynamic>{},
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  final String id;
  final String name;
  final String? projectId;

  /// نص حر من الخادم — يُعرض كما هو (بيانات).
  final String status;
  final DateTime? releasedAt;
  final String? description;
  final Map<String, dynamic> metadata;
  final DateTime createdAt;
  final DateTime updatedAt;
}

/// مشاريع قائمة الفحص الأربعة — أعمدة حالة/دليل حرفية لكل مشروع.
enum ChecklistProject { teacher, nounou, pgos, aiba }

/// حالة مشروع واحد في بند فحص — من `project_statuses` JSONB.
class ChecklistProjectStatus {
  const ChecklistProjectStatus({required this.status, this.evidence});

  factory ChecklistProjectStatus.fromJson(Map<String, dynamic> json) {
    return ChecklistProjectStatus(
      status: json['status'] as String? ?? '',
      evidence: json['evidence'] as String?,
    );
  }

  final String status;
  final String? evidence;
}

class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.checkNumber,
    required this.category,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    this.howToVerify,
    this.teacherStatus,
    this.teacherEvidence,
    this.nounouStatus,
    this.nounouEvidence,
    this.pgosStatus,
    this.pgosEvidence,
    this.aibaStatus,
    this.aibaEvidence,
    this.notes,
    this.projectStatuses = const <String, ChecklistProjectStatus>{},
  });

  factory ChecklistItem.fromJson(Map<String, dynamic> json) {
    final rawStatuses = json['project_statuses'];
    final statuses = <String, ChecklistProjectStatus>{};
    if (rawStatuses is Map<String, dynamic>) {
      for (final entry in rawStatuses.entries) {
        final value = entry.value;
        if (value is Map<String, dynamic>) {
          statuses[entry.key] = ChecklistProjectStatus.fromJson(value);
        }
      }
    }
    return ChecklistItem(
      id: (json['id'] as num).toInt(),
      checkNumber: (json['check_number'] as num).toInt(),
      category: json['category'] as String,
      title: json['title'] as String,
      howToVerify: json['how_to_verify'] as String?,
      teacherStatus: json['teacher_status'] as String?,
      teacherEvidence: json['teacher_evidence'] as String?,
      nounouStatus: json['nounou_status'] as String?,
      nounouEvidence: json['nounou_evidence'] as String?,
      pgosStatus: json['pgos_status'] as String?,
      pgosEvidence: json['pgos_evidence'] as String?,
      aibaStatus: json['aiba_status'] as String?,
      aibaEvidence: json['aiba_evidence'] as String?,
      notes: json['notes'] as String?,
      projectStatuses: statuses,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  final int id;
  final int checkNumber;
  final String category;
  final String title;
  final String? howToVerify;
  final String? teacherStatus;
  final String? teacherEvidence;
  final String? nounouStatus;
  final String? nounouEvidence;
  final String? pgosStatus;
  final String? pgosEvidence;
  final String? aibaStatus;
  final String? aibaEvidence;
  final String? notes;
  final Map<String, ChecklistProjectStatus> projectStatuses;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// حالة مشروع من الأعمدة الحرفية (الأربعة المعروضة في الشاشة).
  String? statusFor(ChecklistProject project) {
    return switch (project) {
      ChecklistProject.teacher => teacherStatus,
      ChecklistProject.nounou => nounouStatus,
      ChecklistProject.pgos => pgosStatus,
      ChecklistProject.aiba => aibaStatus,
    };
  }

  String? evidenceFor(ChecklistProject project) {
    return switch (project) {
      ChecklistProject.teacher => teacherEvidence,
      ChecklistProject.nounou => nounouEvidence,
      ChecklistProject.pgos => pgosEvidence,
      ChecklistProject.aiba => aibaEvidence,
    };
  }
}

/// سجل شركة — `pgos_records` (فاضي حيًا حاليًا — فراغ مصمم).
class PgosRecord {
  const PgosRecord({
    required this.id,
    required this.kind,
    required this.title,
    required this.createdAt,
    this.body,
    this.metadata = const <String, dynamic>{},
  });

  factory PgosRecord.fromJson(Map<String, dynamic> json) {
    return PgosRecord(
      id: json['id'] as String,
      kind: json['kind'] as String,
      title: json['title'] as String,
      body: json['body'] as String?,
      metadata: json['metadata'] is Map<String, dynamic>
          ? json['metadata'] as Map<String, dynamic>
          : const <String, dynamic>{},
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  final String id;

  /// نوع السجل — نص حر من الخادم (بيانات معروضة).
  final String kind;
  final String title;
  final String? body;
  final Map<String, dynamic> metadata;
  final DateTime createdAt;
}

/// قيد دفتر — `pgos_ledger` (append-only؛ `entry` JSONB).
/// البصمات الخام لا تُعرض في الواجهة (قاعدة الويب نفسها) — تُستخدم
/// محليًا لفحص الترابط فقط.
class LedgerEntry {
  const LedgerEntry({
    required this.id,
    required this.seq,
    required this.createdAt,
    this.prevHash,
    this.entryHash,
    this.entry = const <String, dynamic>{},
  });

  factory LedgerEntry.fromJson(Map<String, dynamic> json) {
    final Object? rawEntry = json['entry'];
    Map<String, dynamic> entry = const <String, dynamic>{};
    if (rawEntry is Map<String, dynamic>) {
      entry = rawEntry;
    } else if (rawEntry is String && rawEntry.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawEntry);
        if (decoded is Map<String, dynamic>) entry = decoded;
      } on FormatException {
        entry = const <String, dynamic>{};
      }
    }
    return LedgerEntry(
      id: json['id'] as String,
      seq: (json['seq'] as num).toInt(),
      prevHash: json['prev_hash'] as String?,
      entryHash: json['entry_hash'] as String?,
      entry: entry,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  final String id;
  final int seq;
  final String? prevHash;
  final String? entryHash;
  final Map<String, dynamic> entry;
  final DateTime createdAt;

  /// نوع القيد من جسمه (مفتاح type في الـJSONB) — بيانات معروضة.
  String? get entryType => entry['type'] as String?;

  /// عنوان القيد من جسمه لو موجود (title ثم text).
  String? get entryTitle =>
      (entry['title'] ?? entry['text']) as String?;
}

/// نتيجة فحص ترابط سلسلة الدفتر — ترابط فقط، لا إعادة حساب بصمات.
/// إعادة حساب البصمات (SHA-256) تتم في خط توليد البيانات القانوني
/// وقت النشر (هكذا الويب نفسه: المحوّل الحي لا يعيد تنفيذ التحقق،
/// و`ledgerVerified` عنده null) — فالشاشة تقول «ترابط» ولا تدّعي
/// تحققًا من البصمات نفسها أبدًا.
class LedgerChainResult {
  const LedgerChainResult({
    required this.entryCount,
    required this.linksChecked,
    this.brokenAtSeq,
  });

  final int entryCount;

  /// عدد الروابط المتحقق منها بنجاح قبل أي كسر.
  final int linksChecked;

  /// تسلسل أول قيد كسر الترابط (prev_hash لا يطابق بصمة سابقه،
  /// أو تسلسل غير متزايد) — null يعني السلسلة مترابطة بالكامل.
  final int? brokenAtSeq;

  bool get isLinked => brokenAtSeq == null;
}

/// فحص ترابط السلسلة محليًا: بعد الترتيب بـseq تصاعديًا، كل قيد
/// (غير الأول) لازم prev_hash بتاعه يساوي entry_hash بتاع سابقه.
/// أول قيد (الأصغر seq) هو الأصل — prev_hash بتاعه قد يكون null.
/// تسلسل مكرر/غير متزايد = كسر عند القيد ده.
LedgerChainResult verifyLedgerLinkage(List<LedgerEntry> entries) {
  final sorted = List<LedgerEntry>.from(entries)
    ..sort((a, b) => a.seq.compareTo(b.seq));
  var links = 0;
  for (var i = 1; i < sorted.length; i++) {
    final prev = sorted[i - 1];
    final current = sorted[i];
    if (current.seq <= prev.seq) {
      return LedgerChainResult(
        entryCount: sorted.length,
        linksChecked: links,
        brokenAtSeq: current.seq,
      );
    }
    if (current.prevHash == null || current.prevHash != prev.entryHash) {
      return LedgerChainResult(
        entryCount: sorted.length,
        linksChecked: links,
        brokenAtSeq: current.seq,
      );
    }
    links++;
  }
  return LedgerChainResult(entryCount: sorted.length, linksChecked: links);
}

class Sprint {
  const Sprint({
    required this.id,
    required this.title,
    required this.points,
    required this.createdAt,
    required this.updatedAt,
    this.rangeText,
    this.projects = const <String>[],
  });

  factory Sprint.fromJson(Map<String, dynamic> json) {
    final Object? rawPoints = json['points'];
    return Sprint(
      id: json['id'] as String,
      title: json['title'] as String,
      points: rawPoints is num
          ? rawPoints.toInt()
          : (rawPoints is String ? int.tryParse(rawPoints) ?? 0 : 0),
      rangeText: json['range_text'] as String?,
      projects: stringListFromJson(json['projects']),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  final String id;
  final String title;
  final int points;

  /// نطاق السبرنت كنص من الخادم (بيانات معروضة كما هي).
  final String? rangeText;
  final List<String> projects;
  final DateTime createdAt;
  final DateTime updatedAt;
}

/// بند سبرنت — `pgos_sprint_items` (بلا id: المفتاح sprint_id +
/// issue_identifier؛ الضغط عليه يفتح تفاصيل البند).
class SprintItem {
  const SprintItem({
    required this.sprintId,
    required this.issueIdentifier,
    required this.sortOrder,
  });

  factory SprintItem.fromJson(Map<String, dynamic> json) {
    return SprintItem(
      sprintId: json['sprint_id'] as String,
      issueIdentifier: json['issue_identifier'] as String,
      sortOrder: json['sort_order'] as int? ?? 0,
    );
  }

  final String sprintId;
  final String issueIdentifier;
  final int sortOrder;
}
