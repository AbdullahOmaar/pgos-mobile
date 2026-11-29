import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/core/data/providers.dart';
import 'package:pgos/features/org/domain/models/org.dart';

/// بيانات تبويب هيكل الشركة: أقسام الشركة + موظفوها (تُجلب معًا —
/// فشل أيٍّ منها بلا كاش = حالة خطأ مهذبة للتبويب كله، لا قسم صامت).
class OrgStructureData {
  const OrgStructureData({
    required this.departments,
    required this.employees,
    required this.source,
    this.cachedAt,
  });

  final List<OrgDepartment> departments;
  final List<OrgEmployee> employees;
  final DataSource source;
  final DateTime? cachedAt;
}

/// بيانات تبويب المقر: أقسام المقر + غرفها + موظفوها.
class OfficeData {
  const OfficeData({
    required this.departments,
    required this.rooms,
    required this.employees,
    required this.source,
    this.cachedAt,
  });

  final List<OfficeDepartment> departments;
  final List<OfficeRoom> rooms;
  final List<OfficeEmployee> employees;
  final DataSource source;
  final DateTime? cachedAt;
}

DataSource _combinedSource(List<CachedPage<dynamic>> pages) {
  return pages.any((p) => p.source == DataSource.cached)
      ? DataSource.cached
      : DataSource.live;
}

DateTime? _firstCachedAt(List<CachedPage<dynamic>> pages) {
  for (final page in pages) {
    if (page.cachedAt != null) return page.cachedAt;
  }
  return null;
}

final orgStructureProvider = FutureProvider<OrgStructureData>((ref) async {
  final repo = ref.watch(orgRepositoryProvider);
  final departments = await repo.departments();
  final employees = await repo.employees();
  return OrgStructureData(
    departments: departments.items,
    employees: employees.items,
    source: _combinedSource(<CachedPage<dynamic>>[departments, employees]),
    cachedAt: _firstCachedAt(<CachedPage<dynamic>>[departments, employees]),
  );
});

final officeDataProvider = FutureProvider<OfficeData>((ref) async {
  final repo = ref.watch(orgRepositoryProvider);
  final departments = await repo.officeDepartments();
  final rooms = await repo.officeRooms();
  final employees = await repo.officeEmployees();
  return OfficeData(
    departments: departments.items,
    rooms: rooms.items,
    employees: employees.items,
    source: _combinedSource(
      <CachedPage<dynamic>>[departments, rooms, employees],
    ),
    cachedAt: _firstCachedAt(
      <CachedPage<dynamic>>[departments, rooms, employees],
    ),
  );
});
