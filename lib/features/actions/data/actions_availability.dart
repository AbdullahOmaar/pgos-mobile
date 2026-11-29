/// توفر الأفعال المعتمدة — مصدر الحقيقة الوحيد لحالة «قريبًا» في الواجهة.
/// متحقق حيًا 2026-11-29 (استعلام pg_proc على مشروع اوس): الدالة الوحيدة
/// باسم pgos_ في القاعدة هي `pgos_owner_uid()` — صفر RPCs أفعال منشورة
/// خادميًا، فالأربعة false. أي فعل يتحول true فقط لما RPCه يتنشر خادميًا
/// ويتحقق حيًا بنفس الطريقة — لحدها الواجهة تعرضه «قريبًا» مصممًا
/// (بوابة P2-T2: لا أزرار ميتة ولا خطأ خام).
class ActionsAvailability {
  const ActionsAvailability({
    this.changeIssueStatus = false,
    this.recordTestResult = false,
    this.closeDefect = false,
    this.resolveGuardAlert = false,
  });

  /// RPC: ‏pgos_change_issue_status — غير منشور.
  final bool changeIssueStatus;

  /// RPC: ‏pgos_record_test_result — غير منشور.
  final bool recordTestResult;

  /// RPC: ‏pgos_close_defect — غير منشور.
  final bool closeDefect;

  /// RPC: ‏pgos_resolve_guard_alert — غير منشور.
  final bool resolveGuardAlert;
}
