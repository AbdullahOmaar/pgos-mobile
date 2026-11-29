import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/core/data/repository_base.dart';
import 'package:pgos/features/org/domain/models/org.dart';

/// ريبو التنظيم والمقر — عقود v1 (§3): SSOT للشاشات، قراءة فقط.
/// كل قائمة بترتيب ثابت وصفحات range (أحجام الجداول الحية صغيرة:
/// 5 أقسام شركة / 10 موظفي شركة / 6 أقسام مقر / 6 غرف / 22 موظف مقر —
/// صفحة واحدة بسقف 100 تكفي، والترتيب لا يعتمد على سقف PostgREST).
abstract class OrgRepository {
  Future<CachedPage<OrgDepartment>> departments({bool forceRefresh = false});

  Future<CachedPage<OrgEmployee>> employees({bool forceRefresh = false});

  Future<CachedPage<OfficeDepartment>> officeDepartments({
    bool forceRefresh = false,
  });

  Future<CachedPage<OfficeRoom>> officeRooms({bool forceRefresh = false});

  Future<CachedPage<OfficeEmployee>> officeEmployees({
    bool forceRefresh = false,
  });
}

class SupabaseOrgRepository extends RepositoryBase implements OrgRepository {
  SupabaseOrgRepository(super.service, super.cache);

  static const String _departmentColumns =
      'id, name, color, description, projects, sort_order, '
      'created_at, updated_at';
  static const String _employeeColumns =
      'id, name, initial, color, dept_name, role, status, group_name, '
      'project_ref, sort_order, created_at, updated_at';
  static const String _officeDepartmentColumns =
      'id, name, color, sort_order, created_at, updated_at';
  static const String _officeRoomColumns =
      'id, department_id, name, sort_order, created_at, updated_at';
  static const String _officeEmployeeColumns =
      'id, name, role, department_id, desk, status, tools, current_task, '
      'tasks_open, projects, rating, created_at, updated_at';

  @override
  Future<CachedPage<OrgDepartment>> departments({
    bool forceRefresh = false,
  }) {
    return fetchPage<OrgDepartment>(
      cacheKey: 'org:departments',
      fetchLive: () => service.select(
        'pgos_org_departments',
        columns: _departmentColumns,
        orderBy: 'sort_order',
        ascending: true,
        from: 0,
        to: 99,
      ),
      fromJson: OrgDepartment.fromJson,
      hasMore: false,
      from: 0,
      to: 99,
      forceRefresh: forceRefresh,
    );
  }

  @override
  Future<CachedPage<OrgEmployee>> employees({bool forceRefresh = false}) {
    return fetchPage<OrgEmployee>(
      cacheKey: 'org:employees',
      fetchLive: () => service.select(
        'pgos_org_employees',
        columns: _employeeColumns,
        orderBy: 'sort_order',
        ascending: true,
        from: 0,
        to: 99,
      ),
      fromJson: OrgEmployee.fromJson,
      hasMore: false,
      from: 0,
      to: 99,
      forceRefresh: forceRefresh,
    );
  }

  @override
  Future<CachedPage<OfficeDepartment>> officeDepartments({
    bool forceRefresh = false,
  }) {
    return fetchPage<OfficeDepartment>(
      cacheKey: 'org:office_departments',
      fetchLive: () => service.select(
        'pgos_departments',
        columns: _officeDepartmentColumns,
        orderBy: 'sort_order',
        ascending: true,
        from: 0,
        to: 99,
      ),
      fromJson: OfficeDepartment.fromJson,
      hasMore: false,
      from: 0,
      to: 99,
      forceRefresh: forceRefresh,
    );
  }

  @override
  Future<CachedPage<OfficeRoom>> officeRooms({bool forceRefresh = false}) {
    return fetchPage<OfficeRoom>(
      cacheKey: 'org:office_rooms',
      fetchLive: () => service.select(
        'pgos_office_rooms',
        columns: _officeRoomColumns,
        orderBy: 'sort_order',
        ascending: true,
        from: 0,
        to: 99,
      ),
      fromJson: OfficeRoom.fromJson,
      hasMore: false,
      from: 0,
      to: 99,
      forceRefresh: forceRefresh,
    );
  }

  @override
  Future<CachedPage<OfficeEmployee>> officeEmployees({
    bool forceRefresh = false,
  }) {
    return fetchPage<OfficeEmployee>(
      cacheKey: 'org:office_employees',
      // لا sort_order في `pgos_employees` — الترتيب الثابت بالاسم.
      fetchLive: () => service.select(
        'pgos_employees',
        columns: _officeEmployeeColumns,
        orderBy: 'name',
        ascending: true,
        from: 0,
        to: 99,
      ),
      fromJson: OfficeEmployee.fromJson,
      hasMore: false,
      from: 0,
      to: 99,
      forceRefresh: forceRefresh,
    );
  }
}
