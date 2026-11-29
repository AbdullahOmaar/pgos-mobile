import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/features/org/data/org_repository.dart';
import 'package:pgos/features/org/domain/models/org.dart';

/// وهمي للاختبارات — قوالب متماسكة بشكل الصفوف الحقيقية (أسماء الأقسام
/// والأدوار والحالات من عينة الجداول الحية 2026-11-29، والأعداد أصغر
/// من الحي: الحي 5/10/6/6/22). التجميعات في الشاشة تتحسب من القوالب
/// نفسها فتطابق الاختبارات حرفيًا.
class FakeOrgRepository implements OrgRepository {
  FakeOrgRepository({
    List<OrgDepartment>? departments,
    List<OrgEmployee>? employees,
    List<OfficeDepartment>? officeDepartments,
    List<OfficeRoom>? officeRooms,
    List<OfficeEmployee>? officeEmployees,
  })  : _departments = departments ?? _defaultDepartments,
        _employees = employees ?? _defaultEmployees,
        _officeDepartments = officeDepartments ?? _defaultOfficeDepartments,
        _officeRooms = officeRooms ?? _defaultOfficeRooms,
        _officeEmployees = officeEmployees ?? _defaultOfficeEmployees;

  final List<OrgDepartment> _departments;
  final List<OrgEmployee> _employees;
  final List<OfficeDepartment> _officeDepartments;
  final List<OfficeRoom> _officeRooms;
  final List<OfficeEmployee> _officeEmployees;

  static final DateTime _t = DateTime.utc(2026, 11, 29);

  static final List<OrgDepartment> _defaultDepartments = <OrgDepartment>[
    OrgDepartment(
      id: 'd1',
      name: 'الإدارة',
      color: '#3B3FA3',
      description: 'قيادة الشركة والقرارات',
      projects: <String>['P-3A-4'],
      sortOrder: 0,
      createdAt: _t,
      updatedAt: _t,
    ),
    OrgDepartment(
      id: 'd2',
      name: 'العمليات والإدارة',
      color: '#0090B8',
      description: 'غرفة العمليات والحراسة',
      projects: <String>['P-3A-4'],
      sortOrder: 1,
      createdAt: _t,
      updatedAt: _t,
    ),
    OrgDepartment(
      id: 'd3',
      name: 'تطوير المنتجات',
      color: '#0E9F6E',
      description: 'بنّاءو التطبيقات',
      projects: <String>['P-3A-5', 'P-3A-8', 'P-3A-6'],
      sortOrder: 2,
      createdAt: _t,
      updatedAt: _t,
    ),
  ];

  static final List<OrgEmployee> _defaultEmployees = <OrgEmployee>[
    OrgEmployee(
      id: 'e1',
      name: 'body',
      initial: 'b',
      color: '#3B3FA3',
      deptName: 'الإدارة',
      role: 'المالك وصاحب القرار',
      status: 'متصل',
      groupName: 'المالك',
      sortOrder: 0,
      createdAt: _t,
      updatedAt: _t,
    ),
    OrgEmployee(
      id: 'e2',
      name: 'المدير',
      initial: 'م',
      color: '#0090B8',
      deptName: 'العمليات والإدارة',
      role: 'غرفة العمليات',
      status: 'شغال',
      groupName: 'الإدارة',
      projectRef: 'P-3A-4',
      sortOrder: 1,
      createdAt: _t,
      updatedAt: _t,
    ),
    OrgEmployee(
      id: 'e3',
      name: 'الحارس',
      initial: 'ح',
      color: '#0090B8',
      deptName: 'العمليات والإدارة',
      role: 'حارس الاستمرارية — فحص كل ١٥ دقيقة',
      status: 'متاح',
      groupName: 'الإدارة',
      sortOrder: 2,
      createdAt: _t,
      updatedAt: _t,
    ),
    OrgEmployee(
      id: 'e4',
      name: 'ميزو (مستر)',
      initial: 'م',
      color: '#0E9F6E',
      deptName: 'تطوير المنتجات',
      role: 'تطبيق المدرسين',
      status: 'شغال',
      groupName: 'البنّاؤون',
      projectRef: 'P-3A-5',
      sortOrder: 3,
      createdAt: _t,
      updatedAt: _t,
    ),
    OrgEmployee(
      id: 'e5',
      name: 'بنّاء نونو',
      initial: 'ن',
      color: '#0E9F6E',
      deptName: 'تطوير المنتجات',
      role: 'نظام الحضانة',
      status: 'شغال',
      groupName: 'البنّاؤون',
      projectRef: 'P-3A-8',
      sortOrder: 4,
      createdAt: _t,
      updatedAt: _t,
    ),
  ];

  static final List<OfficeDepartment> _defaultOfficeDepartments =
      <OfficeDepartment>[
    OfficeDepartment(
      id: 'od1',
      name: 'الإدارة',
      color: '#3B3FA3',
      sortOrder: 0,
      createdAt: _t,
      updatedAt: _t,
    ),
    OfficeDepartment(
      id: 'od2',
      name: 'التطوير',
      color: '#0E9F6E',
      sortOrder: 1,
      createdAt: _t,
      updatedAt: _t,
    ),
  ];

  static final List<OfficeRoom> _defaultOfficeRooms = <OfficeRoom>[
    OfficeRoom(
      id: 'r1',
      departmentId: 'od1',
      name: 'غرفة المدير',
      sortOrder: 0,
      createdAt: _t,
      updatedAt: _t,
    ),
    OfficeRoom(
      id: 'r2',
      departmentId: 'od1',
      name: 'غرفة الاجتماعات',
      sortOrder: 1,
      createdAt: _t,
      updatedAt: _t,
    ),
    OfficeRoom(
      id: 'r3',
      departmentId: 'od2',
      name: 'غرفة البنّائين',
      sortOrder: 0,
      createdAt: _t,
      updatedAt: _t,
    ),
  ];

  static final List<OfficeEmployee> _defaultOfficeEmployees =
      <OfficeEmployee>[
    OfficeEmployee(
      id: 'oe1',
      name: 'المدير',
      role: 'مدير العمليات',
      departmentId: 'od1',
      desk: 'مكتب 1',
      status: 'شغال',
      tools: <String>['Slack', 'Linear'],
      currentTask: 'متابعة الموجة 7',
      tasksOpen: 5,
      projects: <String>['P-3A-4'],
      rating: 4.5,
      createdAt: _t,
      updatedAt: _t,
    ),
    OfficeEmployee(
      id: 'oe2',
      name: 'الحارس',
      role: 'حارس الاستمرارية',
      departmentId: 'od1',
      desk: 'مكتب 2',
      status: 'متاح',
      tools: <String>['Supabase'],
      currentTask: 'فحص كل 15 دقيقة',
      tasksOpen: 1,
      projects: <String>[],
      rating: 5,
      createdAt: _t,
      updatedAt: _t,
    ),
    OfficeEmployee(
      id: 'oe3',
      name: 'ميزو',
      role: 'بنّاء مستر',
      departmentId: 'od2',
      desk: 'مكتب 3',
      status: 'شغال',
      tools: <String>['Flutter', 'Supabase'],
      currentTask: 'فيز 2 — التنظيم والسجل',
      tasksOpen: 3,
      projects: <String>['P-3A-5'],
      rating: 4,
      createdAt: _t,
      updatedAt: _t,
    ),
    OfficeEmployee(
      id: 'oe4',
      name: 'سند',
      role: 'منتج فيديو',
      desk: null,
      status: 'متاح',
      tools: <String>[],
      tasksOpen: 0,
      projects: <String>['P-3A-6'],
      rating: null,
      createdAt: _t,
      updatedAt: _t,
    ),
  ];

  CachedPage<T> _page<T>(List<T> items) {
    return CachedPage<T>(
      items: List<T>.from(items),
      state: items.isEmpty ? CacheState.empty : CacheState.fresh,
      source: DataSource.live,
    );
  }

  @override
  Future<CachedPage<OrgDepartment>> departments({
    bool forceRefresh = false,
  }) async =>
      _page(_departments);

  @override
  Future<CachedPage<OrgEmployee>> employees({
    bool forceRefresh = false,
  }) async =>
      _page(_employees);

  @override
  Future<CachedPage<OfficeDepartment>> officeDepartments({
    bool forceRefresh = false,
  }) async =>
      _page(_officeDepartments);

  @override
  Future<CachedPage<OfficeRoom>> officeRooms({
    bool forceRefresh = false,
  }) async =>
      _page(_officeRooms);

  @override
  Future<CachedPage<OfficeEmployee>> officeEmployees({
    bool forceRefresh = false,
  }) async =>
      _page(_officeEmployees);
}
