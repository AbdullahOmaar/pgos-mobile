import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pgos/core/data/cache_state.dart';
import 'package:pgos/core/ui/async_state.dart';
import 'package:pgos/core/ui/data_state_view.dart';
import 'package:pgos/core/widgets/freshness_badge.dart';
import 'package:pgos/core/widgets/status_chip.dart';
import 'package:pgos/features/org/domain/models/org.dart';
import 'package:pgos/features/org/ui/org_label.dart';
import 'package:pgos/features/org/ui/org_providers.dart';
import 'package:pgos/l10n/app_localizations.dart';

/// التنظيم والمقر — تبويبان: هيكل الشركة (أقسام `pgos_org_*` وموظفوها
/// مجمعين بالقسم ثم المجموعة) والمقر (أقسام `pgos_departments` بغرفها
/// وموظفي `pgos_employees` مجمعين بالقسم). قراءة فقط — عقود §2-8.
/// الموظف اللي قسمه مش معروف بيظهر في قسم «بدون قسم» — لا سطح ناقص
/// صامت أبدًا.
class OrgView extends StatelessWidget {
  const OrgView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.org_title),
          bottom: TabBar(
            tabs: <Tab>[
              Tab(text: l10n.org_structure_tab),
              Tab(text: l10n.org_office_tab),
            ],
          ),
        ),
        body: const TabBarView(
          children: <Widget>[_StructureTab(), _OfficeTab()],
        ),
      ),
    );
  }
}

Color? _parseColor(String? hex) {
  if (hex == null) return null;
  final cleaned = hex.replaceAll('#', '');
  if (cleaned.length != 6) return null;
  final value = int.tryParse(cleaned, radix: 16);
  return value == null ? null : Color(0xFF000000 | value);
}

String _initialOf(String? initial, String name) {
  final source = (initial != null && initial.isNotEmpty) ? initial : name;
  if (source.isEmpty) return '?';
  return String.fromCharCode(source.runes.first);
}

// ---------------------------------------------------------------------------
// هيكل الشركة
// ---------------------------------------------------------------------------

class _StructureTab extends ConsumerWidget {
  const _StructureTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(orgStructureProvider);
    return UiStateView<OrgStructureData>(
      state: uiStateFromAsync(async),
      onRetry: () => ref.invalidate(orgStructureProvider),
      dataBuilder: (data) {
        final l10n = AppLocalizations.of(context);
        if (data.departments.isEmpty && data.employees.isEmpty) {
          return EmptyStateView(message: l10n.org_empty_structure);
        }
        final knownNames = data.departments.map((d) => d.name).toSet();
        final orphans = data.employees
            .where((e) => e.deptName == null || !knownNames.contains(e.deptName))
            .toList();
        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(orgStructureProvider);
            await ref.read(orgStructureProvider.future);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            children: <Widget>[
              if (data.source == DataSource.cached)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: FreshnessBadge(
                    freshness: DataFreshness.cached,
                    cachedAt: data.cachedAt,
                  ),
                ),
              for (final department in data.departments) ...<Widget>[
                _DepartmentHeader(
                  name: department.name,
                  colorHex: department.color,
                  description: department.description,
                  projects: department.projects,
                ),
                _EmployeeGroups(
                  employees: data.employees
                      .where((e) => e.deptName == department.name)
                      .toList(),
                ),
                const SizedBox(height: 8),
              ],
              if (orphans.isNotEmpty) ...<Widget>[
                _DepartmentHeader(name: l10n.org_no_department),
                _EmployeeGroups(employees: orphans),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// تجميع موظفي قسم بالمجموعة (group_name) بترتيب أول ظهور —
/// اللي بلا مجموعة بيظهروا بلا عنوان فرعي.
class _EmployeeGroups extends StatelessWidget {
  const _EmployeeGroups({required this.employees});

  final List<OrgEmployee> employees;

  @override
  Widget build(BuildContext context) {
    final groups = <String?, List<OrgEmployee>>{};
    for (final employee in employees) {
      groups.putIfAbsent(employee.groupName, () => <OrgEmployee>[]).add(employee);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (final entry in groups.entries) ...<Widget>[
          if (entry.key != null)
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 8),
              child: Text(
                entry.key!,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
          for (final employee in entry.value)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _OrgEmployeeCard(employee: employee),
            ),
        ],
      ],
    );
  }
}

class _OrgEmployeeCard extends StatelessWidget {
  const _OrgEmployeeCard({required this.employee});

  final OrgEmployee employee;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final color = _parseColor(employee.color);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            CircleAvatar(
              backgroundColor: color,
              child: Text(
                _initialOf(employee.initial, employee.name),
                style: TextStyle(
                  color: color == null
                      ? null
                      : ThemeData.estimateBrightnessForColor(color) ==
                              Brightness.dark
                          ? Colors.white
                          : Colors.black,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(employee.name, style: textTheme.titleMedium),
                  if (employee.role != null &&
                      employee.role!.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 2),
                    Text(employee.role!, style: textTheme.bodySmall),
                  ],
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: <Widget>[
                      if (employee.status != null &&
                          employee.status!.isNotEmpty)
                        StatusChip(
                          label: employee.status!,
                          tone: employeeStatusTone(employee.status),
                        ),
                      if (employee.projectRef != null &&
                          employee.projectRef!.isNotEmpty)
                        StatusChip(
                          label: employee.projectRef!,
                          tone: StatusTone.info,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// المقر
// ---------------------------------------------------------------------------

class _OfficeTab extends ConsumerWidget {
  const _OfficeTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(officeDataProvider);
    return UiStateView<OfficeData>(
      state: uiStateFromAsync(async),
      onRetry: () => ref.invalidate(officeDataProvider),
      dataBuilder: (data) {
        final l10n = AppLocalizations.of(context);
        if (data.departments.isEmpty && data.employees.isEmpty) {
          return EmptyStateView(message: l10n.org_empty_office);
        }
        final knownIds = data.departments.map((d) => d.id).toSet();
        final orphans = data.employees
            .where(
              (e) => e.departmentId == null || !knownIds.contains(e.departmentId),
            )
            .toList();
        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(officeDataProvider);
            await ref.read(officeDataProvider.future);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            children: <Widget>[
              if (data.source == DataSource.cached)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: FreshnessBadge(
                    freshness: DataFreshness.cached,
                    cachedAt: data.cachedAt,
                  ),
                ),
              for (final department in data.departments) ...<Widget>[
                _DepartmentHeader(
                  name: department.name,
                  colorHex: department.color,
                ),
                _RoomsRow(
                  rooms: data.rooms
                      .where((r) => r.departmentId == department.id)
                      .toList(),
                ),
                for (final employee in data.employees.where(
                  (e) => e.departmentId == department.id,
                ))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _OfficeEmployeeCard(employee: employee),
                  ),
                const SizedBox(height: 8),
              ],
              if (orphans.isNotEmpty) ...<Widget>[
                _DepartmentHeader(name: l10n.org_no_department),
                for (final employee in orphans)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _OfficeEmployeeCard(employee: employee),
                  ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _RoomsRow extends StatelessWidget {
  const _RoomsRow({required this.rooms});

  final List<OfficeRoom> rooms;

  @override
  Widget build(BuildContext context) {
    if (rooms.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.org_rooms_title, style: textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: <Widget>[
              for (final room in rooms)
                StatusChip(label: room.name, tone: StatusTone.neutral),
            ],
          ),
        ],
      ),
    );
  }
}

class _OfficeEmployeeCard extends StatelessWidget {
  const _OfficeEmployeeCard({required this.employee});

  final OfficeEmployee employee;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: InkWell(
        onTap: () => _showEmployeeDetails(context, employee),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Text(employee.name, style: textTheme.titleMedium),
                  ),
                  if (employee.status != null &&
                      employee.status!.isNotEmpty) ...<Widget>[
                    const SizedBox(width: 8),
                    StatusChip(
                      label: employee.status!,
                      tone: employeeStatusTone(employee.status),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 2),
              Text(employee.role, style: textTheme.bodySmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 2,
                children: <Widget>[
                  if (employee.desk != null && employee.desk!.isNotEmpty)
                    Text(
                      l10n.org_desk(employee.desk!),
                      style: textTheme.bodySmall,
                    ),
                  Text(
                    l10n.org_tasks_open(employee.tasksOpen),
                    style: textTheme.bodySmall,
                  ),
                  if (employee.rating != null)
                    Text(
                      l10n.org_rating(employee.rating!.toStringAsFixed(1)),
                      style: textTheme.bodySmall,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// تفاصيل موظف المقر — ورقة سفلية بكل الحقول الحرفية (مكتب/مهمة
/// حالية/مهام مفتوحة/تقييم/أدوات/مشاريع).
void _showEmployeeDetails(BuildContext context, OfficeEmployee employee) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (BuildContext sheetContext) {
      final l10n = AppLocalizations.of(sheetContext);
      final textTheme = Theme.of(sheetContext).textTheme;
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Text(employee.name, style: textTheme.titleLarge),
                  ),
                  if (employee.status != null &&
                      employee.status!.isNotEmpty)
                    StatusChip(
                      label: employee.status!,
                      tone: employeeStatusTone(employee.status),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(employee.role, style: textTheme.bodyMedium),
              const SizedBox(height: 12),
              if (employee.desk != null && employee.desk!.isNotEmpty)
                _DetailLine(text: l10n.org_desk(employee.desk!)),
              if (employee.currentTask != null &&
                  employee.currentTask!.isNotEmpty)
                _DetailLine(
                  text: l10n.org_current_task(employee.currentTask!),
                ),
              _DetailLine(text: l10n.org_tasks_open(employee.tasksOpen)),
              if (employee.rating != null)
                _DetailLine(
                  text: l10n.org_rating(
                    employee.rating!.toStringAsFixed(1),
                  ),
                ),
              if (employee.tools.isNotEmpty) ...<Widget>[
                const SizedBox(height: 12),
                Text(l10n.org_tools_title, style: textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: <Widget>[
                    for (final tool in employee.tools)
                      StatusChip(label: tool, tone: StatusTone.neutral),
                  ],
                ),
              ],
              if (employee.projects.isNotEmpty) ...<Widget>[
                const SizedBox(height: 12),
                Text(l10n.org_projects_title, style: textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: <Widget>[
                    for (final project in employee.projects)
                      StatusChip(label: project, tone: StatusTone.info),
                  ],
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
    );
  }
}

// ---------------------------------------------------------------------------
// مشترك
// ---------------------------------------------------------------------------

class _DepartmentHeader extends StatelessWidget {
  const _DepartmentHeader({
    required this.name,
    this.colorHex,
    this.description,
    this.projects = const <String>[],
  });

  final String name;
  final String? colorHex;
  final String? description;
  final List<String> projects;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final color = _parseColor(colorHex);
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              if (color != null) ...<Widget>[
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(child: Text(name, style: textTheme.titleLarge)),
            ],
          ),
          if (description != null && description!.isNotEmpty) ...<Widget>[
            const SizedBox(height: 4),
            Text(description!, style: textTheme.bodySmall),
          ],
          if (projects.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: <Widget>[
                for (final project in projects)
                  StatusChip(label: project, tone: StatusTone.info),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
