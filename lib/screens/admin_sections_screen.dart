import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/section_model.dart';
import '../services/image_upload_service.dart';
import '../services/section_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/smart_network_image.dart';

/// شاشة إدارة الأقسام المخصصة والتحكم الكامل بصلاحيات الإضافة
class AdminSectionsScreen extends StatefulWidget {
  const AdminSectionsScreen({super.key});

  @override
  State<AdminSectionsScreen> createState() => _AdminSectionsScreenState();
}

class _AdminSectionsScreenState extends State<AdminSectionsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  final SectionService _service = SectionService();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _refresh();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    await context.read<AppState>().loadSectionsAndControls();
    if (mounted) setState(() => _loading = false);
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _openSectionForm({AppSection? existing}) async {
    final state = context.read<AppState>();
    if (existing == null && !state.additionControls.canAddCustomSections) {
      _snack('تم إيقاف إضافة الأقسام الجديدة من تبويب «التحكم بالإضافة»');
      return;
    }

    final nameArCtrl = TextEditingController(text: existing?.nameAr ?? '');
    final nameEnCtrl = TextEditingController(text: existing?.nameEn ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    String iconKey = existing?.iconKey ?? 'restaurant';
    String colorHex = existing?.colorHex ?? kSectionColors.first;
    bool isActive = existing?.isActive ?? true;
    bool allowAdding = existing?.allowAdding ?? true;
    bool saving = false;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setS) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                18,
                18,
                18,
                MediaQuery.of(ctx).viewInsets.bottom + 18,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: parseHexColor(colorHex).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            kSectionIcons[iconKey] ?? Icons.grid_view_rounded,
                            color: parseHexColor(colorHex),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            existing == null
                                ? 'إضافة قسم جديد'
                                : 'تعديل القسم',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: nameArCtrl,
                      decoration: const InputDecoration(
                        labelText: 'اسم القسم بالعربية *',
                        hintText: 'مثال: مطاعم، شاليهات، فعاليات، مرشدين...',
                        prefixIcon: Icon(Icons.title_rounded),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: nameEnCtrl,
                      decoration: const InputDecoration(
                        labelText: 'اسم القسم بالإنجليزية (اختياري)',
                        hintText: 'e.g. Restaurants, Events...',
                        prefixIcon: Icon(Icons.translate_rounded),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: descCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'وصف مختصر للقسم',
                        prefixIcon: Icon(Icons.notes_rounded),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'أيقونة الخدمة (${kSectionIcons.length} رمز متاح — المختار: ${kSectionIconLabels[iconKey] ?? iconKey})',
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 165,
                      child: SingleChildScrollView(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: kSectionIcons.entries.map((e) {
                            final selected = e.key == iconKey;
                            final col = parseHexColor(colorHex);
                            final lbl = kSectionIconLabels[e.key] ?? e.key;
                            return Tooltip(
                              message: lbl,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () => setS(() => iconKey = e.key),
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? col
                                        : Theme.of(ctx).cardColor,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: selected
                                          ? col
                                          : Theme.of(ctx)
                                              .dividerColor
                                              .withOpacity(0.5),
                                    ),
                                  ),
                                  child: Icon(
                                    e.value,
                                    size: 21,
                                    color: selected ? Colors.white : col,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'لون القسم',
                      style:
                          TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: kSectionColors.map((hex) {
                        final selected = hex == colorHex;
                        final c = parseHexColor(hex);
                        return InkWell(
                          borderRadius: BorderRadius.circular(999),
                          onTap: () => setS(() => colorHex = hex),
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: c,
                              shape: BoxShape.circle,
                              border: selected
                                  ? Border.all(
                                      color: Theme.of(ctx)
                                          .colorScheme
                                          .onSurface,
                                      width: 2.5,
                                    )
                                  : null,
                            ),
                            child: selected
                                ? const Icon(Icons.check,
                                    size: 18, color: Colors.white)
                                : null,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('إظهار القسم في الشاشة الرئيسية',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: const Text(
                          'عند الإيقاف يختفي القسم عن العملاء مع بقاء بياناته'),
                      value: isActive,
                      onChanged: (v) => setS(() => isActive = v),
                    ),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('السماح بالإضافة داخل هذا القسم',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: const Text(
                          'قفل أو فتح زر إضافة العناصر الجديدة داخل القسم'),
                      value: allowAdding,
                      onChanged: (v) => setS(() => allowAdding = v),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: saving
                            ? null
                            : () async {
                                final arName = nameArCtrl.text.trim();
                                if (arName.isEmpty) {
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                    const SnackBar(
                                        content:
                                            Text('يرجى إدخال اسم القسم أولاً')),
                                  );
                                  return;
                                }
                                setS(() => saving = true);
                                final sec = AppSection(
                                  id: existing?.id ?? '',
                                  nameAr: arName,
                                  nameEn: nameEnCtrl.text.trim(),
                                  description: descCtrl.text.trim(),
                                  iconKey: iconKey,
                                  colorHex: colorHex,
                                  isActive: isActive,
                                  allowAdding: allowAdding,
                                  sortOrder: existing?.sortOrder ??
                                      state.customSections.length,
                                  createdAt: existing?.createdAt,
                                );
                                await state.saveCustomSection(sec,
                                    isEdit: existing != null);
                                if (ctx.mounted) Navigator.pop(ctx, true);
                              },
                        style: FilledButton.styleFrom(
                          backgroundColor: TIColors.orangeDeep,
                          minimumSize: const Size.fromHeight(48),
                        ),
                        icon: saving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(Icons.save_rounded),
                        label: Text(
                          existing == null ? 'حفظ القسم الجديد' : 'حفظ التعديل',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (saved == true) {
      _snack(existing == null ? 'تمت إضافة القسم بنجاح' : 'تم تحديث القسم');
    }
  }

  Future<void> _confirmDeleteSection(AppSection sec) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('حذف القسم'),
        content: Text(
            'هل أنت متأكد من حذف قسم «${sec.nameAr}» وجميع العناصر المرتبطة به؟'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(d, false),
              child: const Text('إلغاء')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: TIColors.danger),
            onPressed: () => Navigator.pop(d, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await context.read<AppState>().deleteCustomSection(sec.id);
      _snack('تم حذف القسم «${sec.nameAr}»');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final sections = state.customSections;
    final controls = state.additionControls;

    return Scaffold(
      appBar: AppBar(
        title: const Text('الأقسام والتحكم بالإضافة'),
        actions: [
          IconButton(
            tooltip: 'تحديث',
            onPressed: _loading ? null : _refresh,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(icon: Icon(Icons.grid_view_rounded), text: 'الأقسام المخصصة'),
            Tab(icon: Icon(Icons.tune_rounded), text: 'التحكم بالإضافة'),
          ],
        ),
      ),
      floatingActionButton: ListenableBuilder(
        listenable: _tabs,
        builder: (_, __) {
          if (_tabs.index != 0) return const SizedBox.shrink();
          final allowed = controls.canAddCustomSections;
          return FloatingActionButton.extended(
            onPressed: () => _openSectionForm(),
            backgroundColor: allowed ? TIColors.orangeDeep : Colors.grey,
            foregroundColor: Colors.white,
            icon: Icon(allowed ? Icons.add_rounded : Icons.lock_rounded),
            label: Text(allowed ? 'إضافة قسم' : 'الإضافة مقفلة'),
          );
        },
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _buildSectionsTab(sections, controls),
          _buildControlsTab(state, controls),
        ],
      ),
    );
  }

  Widget _buildSectionsTab(
      List<AppSection> sections, AdditionControls controls) {
    final activeCount = sections.where((s) => s.isActive).length;
    final openAddCount = sections.where((s) => s.allowAdding).length;

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          if (!controls.canAddCustomSections)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: TIColors.danger.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: TIColors.danger.withOpacity(0.35)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.lock_outline_rounded, color: TIColors.danger),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'إضافة الأقسام الجديدة متوقفة حالياً من تبويب «التحكم بالإضافة».',
                      style:
                          TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          Row(
            children: [
              _statBox('إجمالي الأقسام', '${sections.length}',
                  TIColors.orangeDeep),
              const SizedBox(width: 10),
              _statBox('المفعّلة', '$activeCount', TIColors.success),
              const SizedBox(width: 10),
              _statBox('تقبل الإضافة', '$openAddCount', TIColors.cardRent),
            ],
          ),
          const SizedBox(height: 16),
          if (_loading && sections.isEmpty)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (sections.isEmpty)
            Container(
              padding: const EdgeInsets.all(26),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: Theme.of(context).dividerColor.withOpacity(0.5),
                ),
              ),
              child: Column(
                children: [
                  Icon(Icons.dashboard_customize_rounded,
                      size: 46, color: TIColors.orangeDeep.withOpacity(0.75)),
                  const SizedBox(height: 10),
                  const Text(
                    'لا توجد أقسام مخصصة بعد',
                    style:
                        TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'يمكنك إنشاء أقسام جديدة (مثل: مطاعم، شاليهات، فعاليات، مرشدين) وستظهر تلقائياً في الشاشة الرئيسية للعملاء مع تحكم كامل بالإضافة والعناصر.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 12.5, color: Theme.of(context).hintColor),
                  ),
                ],
              ),
            )
          else
            for (var i = 0; i < sections.length; i++)
              _sectionCard(sections[i], i, sections.length),
        ],
      ),
    );
  }

  Widget _statBox(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Theme.of(context).dividerColor.withOpacity(0.5),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value,
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w900, color: color)),
            const SizedBox(height: 2),
            Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 11.5,
                    color: Theme.of(context).hintColor,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _sectionCard(AppSection sec, int index, int total) {
    final state = context.read<AppState>();
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: sec.isActive
              ? sec.color.withOpacity(0.35)
              : Theme.of(context).dividerColor.withOpacity(0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: sec.color.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(sec.iconData, color: sec.color, size: 23),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            sec.nameAr,
                            style: const TextStyle(
                                fontWeight: FontWeight.w900, fontSize: 15),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: (sec.isActive
                                    ? TIColors.success
                                    : Colors.grey)
                                .withOpacity(0.15),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            sec.isActive ? 'ظاهر' : 'مخفي',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color:
                                  sec.isActive ? TIColors.success : Colors.grey,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (sec.description.isNotEmpty)
                      Text(
                        sec.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 12, color: Theme.of(context).hintColor),
                      ),
                  ],
                ),
              ),
              if (index > 0)
                IconButton(
                  tooltip: 'تقديم للأعلى',
                  icon: const Icon(Icons.arrow_upward_rounded, size: 18),
                  onPressed: () => state.reorderCustomSection(index, index - 1),
                ),
              if (index < total - 1)
                IconButton(
                  tooltip: 'تأخير للأسفل',
                  icon: const Icon(Icons.arrow_downward_rounded, size: 18),
                  onPressed: () => state.reorderCustomSection(index, index + 1),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: SwitchListTile.adaptive(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('تفعيل القسم',
                      style:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  value: sec.isActive,
                  onChanged: (v) => state.saveCustomSection(
                    sec.copyWith(isActive: v),
                    isEdit: true,
                  ),
                ),
              ),
              Expanded(
                child: SwitchListTile.adaptive(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('السماح بالإضافة',
                      style:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  value: sec.allowAdding,
                  onChanged: (v) => state.saveCustomSection(
                    sec.copyWith(allowAdding: v),
                    isEdit: true,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonalIcon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AdminSectionItemsScreen(
                        section: sec,
                        service: _service,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.list_alt_rounded, size: 17),
                label: const Text('إدارة العناصر'),
              ),
              OutlinedButton.icon(
                onPressed: () => _openSectionForm(existing: sec),
                icon: const Icon(Icons.edit_rounded, size: 17),
                label: const Text('تعديل'),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: TIColors.danger,
                  side: BorderSide(color: TIColors.danger.withOpacity(0.4)),
                ),
                onPressed: () => _confirmDeleteSection(sec),
                icon: const Icon(Icons.delete_outline_rounded, size: 17),
                label: const Text('حذف'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildControlsTab(AppState state, AdditionControls controls) {
    Future<void> update(AdditionControls next) async {
      await state.updateAdditionControls(next);
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: controls.globalAddingEnabled
                ? TravixoFX.orange
                : const LinearGradient(
                    colors: [Color(0xFF475569), Color(0xFF334155)],
                  ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Icon(
                controls.globalAddingEnabled
                    ? Icons.lock_open_rounded
                    : Icons.lock_rounded,
                color: Colors.white,
                size: 30,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'المفتاح الرئيسي للتحكم بالإضافة',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      controls.globalAddingEnabled
                          ? 'الإضافة مفعّلة في التطبيق — يمكنك تخصيص كل قسم أدناه'
                          : 'جميع عمليات الإضافة الجديدة مقفلة حالياً على مستوى التطبيق',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: controls.globalAddingEnabled,
                activeColor: Colors.white,
                onChanged: (v) =>
                    update(controls.copyWith(globalAddingEnabled: v)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _controlCard(
          title: 'صلاحيات الإضافة حسب القسم',
          children: [
            _controlSwitch(
              icon: Icons.dashboard_customize_rounded,
              color: TIColors.orangeDeep,
              title: 'إضافة أقسام جديدة',
              subtitle: 'السماح بإنشاء أقسام جديدة في الشاشة الرئيسية',
              value: controls.allowAddCustomSections,
              enabled: controls.globalAddingEnabled,
              onChanged: (v) =>
                  update(controls.copyWith(allowAddCustomSections: v)),
            ),
            _controlSwitch(
              icon: Icons.hotel_rounded,
              color: TIColors.cardHotels,
              title: 'إضافة فنادق جديدة',
              subtitle: 'تفعيل أو إيقاف زر إضافة فندق في إدارة الفنادق',
              value: controls.allowAddHotels,
              enabled: controls.globalAddingEnabled,
              onChanged: (v) => update(controls.copyWith(allowAddHotels: v)),
            ),
            _controlSwitch(
              icon: Icons.beach_access_rounded,
              color: TIColors.cardResorts,
              title: 'إضافة منتجعات واستراحات',
              subtitle: 'تفعيل أو إيقاف زر إضافة منتجع في إدارة المنتجعات',
              value: controls.allowAddResorts,
              enabled: controls.globalAddingEnabled,
              onChanged: (v) => update(controls.copyWith(allowAddResorts: v)),
            ),
            _controlSwitch(
              icon: Icons.directions_car_rounded,
              color: TIColors.cardRent,
              title: 'إضافة سيارات للأسطول',
              subtitle: 'تفعيل أو إيقاف زر إضافة سيارة في إدارة السيارات',
              value: controls.allowAddVehicles,
              enabled: controls.globalAddingEnabled,
              onChanged: (v) => update(controls.copyWith(allowAddVehicles: v)),
            ),
            _controlSwitch(
              icon: Icons.badge_rounded,
              color: TIColors.cardPlaces,
              title: 'إضافة سائقين جدد',
              subtitle: 'تفعيل أو إيقاف زر إضافة سائق في إدارة السائقين',
              value: controls.allowAddDrivers,
              enabled: controls.globalAddingEnabled,
              onChanged: (v) => update(controls.copyWith(allowAddDrivers: v)),
            ),
            _controlSwitch(
              icon: Icons.local_offer_rounded,
              color: TIColors.orange,
              title: 'إضافة عروض وتخفيضات',
              subtitle: 'تفعيل أو إيقاف إنشاء عروض جديدة',
              value: controls.allowAddOffers,
              enabled: controls.globalAddingEnabled,
              onChanged: (v) => update(controls.copyWith(allowAddOffers: v)),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _controlCard(
          title: 'التحكم بعرض وترتيب الخدمات الرئيسية الأساسية',
          children: [
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              secondary: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: TIColors.orangeDeep.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.view_module_rounded,
                    color: TIColors.orangeDeep, size: 20),
              ),
              title: const Text(
                'تفعيل زر «عرض المزيد» إذا زادت عن 8 خدمات',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
              ),
              subtitle: const Text(
                'اختياري: عند التفعيل تظهر 7 خدمات والبطاقة الثامنة «عرض المزيد»، وعند الإيقاف تظهر كل الخدمات مباشرة',
                style: TextStyle(fontSize: 11.5),
              ),
              value: controls.collapseServicesAfterEight,
              onChanged: (v) =>
                  update(controls.copyWith(collapseServicesAfterEight: v)),
            ),
            const Divider(height: 16),
            for (var i = 0; i < controls.effectiveBuiltInOrder.length; i++) ...[
              Builder(builder: (_) {
                final order = controls.effectiveBuiltInOrder;
                final key = order[i];
                final visible = controls.isBuiltInVisible(key);
                final label = kBuiltInServiceNamesAr[key] ?? key;
                final icon = kBuiltInServiceIcons[key] ?? Icons.apps_rounded;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Icon(icon,
                          size: 20,
                          color: visible ? TIColors.orangeDeep : Colors.grey),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          label,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13.5,
                            color: visible ? null : Colors.grey,
                            decoration: visible
                                ? null
                                : TextDecoration.lineThrough,
                          ),
                        ),
                      ),
                      if (i > 0)
                        IconButton(
                          tooltip: 'تقديم للأعلى',
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(Icons.arrow_upward_rounded, size: 18),
                          onPressed: () {
                            final next = List<String>.from(order);
                            final moved = next.removeAt(i);
                            next.insert(i - 1, moved);
                            update(controls.copyWith(builtInServiceOrder: next));
                          },
                        ),
                      if (i < order.length - 1)
                        IconButton(
                          tooltip: 'تأخير للأسفل',
                          visualDensity: VisualDensity.compact,
                          icon:
                              const Icon(Icons.arrow_downward_rounded, size: 18),
                          onPressed: () {
                            final next = List<String>.from(order);
                            final moved = next.removeAt(i);
                            next.insert(i + 1, moved);
                            update(controls.copyWith(builtInServiceOrder: next));
                          },
                        ),
                      Switch.adaptive(
                        value: visible,
                        onChanged: (v) {
                          final hidden =
                              List<String>.from(controls.hiddenBuiltInServices);
                          if (v) {
                            hidden.remove(key);
                          } else if (!hidden.contains(key)) {
                            hidden.add(key);
                          }
                          update(
                              controls.copyWith(hiddenBuiltInServices: hidden));
                        },
                      ),
                    ],
                  ),
                );
              }),
            ],
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => update(controls.copyWith(
                builtInServiceOrder: kDefaultBuiltInServiceOrder,
                hiddenBuiltInServices: const [],
              )),
              icon: const Icon(Icons.restore_rounded, size: 18),
              label: const Text('استعادة الترتيب والإظهار الافتراضي'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _controlCard(
          title: 'البانرات المتحركة في الواجهة الرئيسية (${controls.heroBanners.length})',
          children: [
            Text(
              'أضف عدة صور وعناوين لتتحرك تلقائياً في أعلى الصفحة الرئيسية (تُضغط الصور تلقائياً قبل الرفع).',
              style: TextStyle(fontSize: 12, color: Theme.of(context).hintColor),
            ),
            const SizedBox(height: 10),
            for (var i = 0; i < controls.heroBanners.length; i++)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Theme.of(context).dividerColor.withOpacity(0.5),
                  ),
                ),
                child: Row(
                  children: [
                    SmartNetworkImage(
                      url: controls.heroBanners[i].imageUrl,
                      width: 68,
                      height: 48,
                      cacheWidth: 200,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            controls.heroBanners[i].titleAr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 13),
                          ),
                          if (controls.heroBanners[i].subtitleAr.isNotEmpty)
                            Text(
                              controls.heroBanners[i].subtitleAr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 11.5,
                                  color: Theme.of(context).hintColor),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'حذف البانر',
                      icon: const Icon(Icons.delete_outline_rounded,
                          color: TIColors.danger, size: 20),
                      onPressed: () {
                        final list =
                            List<HeroBannerSlide>.from(controls.heroBanners)
                              ..removeAt(i);
                        update(controls.copyWith(heroBanners: list));
                      },
                    ),
                  ],
                ),
              ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: () => _openAddBannerDialog(controls, update),
                  icon: const Icon(Icons.add_photo_alternate_rounded, size: 18),
                  label: const Text('إضافة بانر متحرك'),
                ),
                if (controls.heroBanners.isNotEmpty)
                  OutlinedButton.icon(
                    onPressed: () => update(controls.copyWith(
                      heroBanners: const [],
                      heroBannerUrl: '',
                    )),
                    icon: const Icon(Icons.restore_rounded, size: 18),
                    label: const Text('استعادة البانرات الافتراضية'),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        _controlCard(
          title: 'ضبط النشر التلقائي',
          children: [
            _controlSwitch(
              icon: Icons.verified_user_rounded,
              color: TIColors.cardPlans,
              title: 'حفظ العناصر الجديدة كمسودة (غير منشورة)',
              subtitle:
                  'عند التفعيل تُضاف العناصر الجديدة للأقسام المخصصة بحالة «مخفي» حتى تراجعها وتفعّلها يدوياً',
              value: controls.requireReviewBeforePublish,
              enabled: true,
              onChanged: (v) =>
                  update(controls.copyWith(requireReviewBeforePublish: v)),
            ),
          ],
        ),
      ],
    );
  }


  Future<void> _openAddBannerDialog(
    AdditionControls controls,
    Future<void> Function(AdditionControls next) update,
  ) async {
    final imgCtrl = TextEditingController();
    final badgeCtrl = TextEditingController(text: 'عروض TRAVIXO');
    final titleCtrl = TextEditingController();
    final subCtrl = TextEditingController();
    bool uploading = false;

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.fromLTRB(
            18,
            18,
            18,
            MediaQuery.of(ctx).viewInsets.bottom + 18,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'إضافة بانر متحرك جديد',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 12),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: imgCtrl,
                  builder: (_, val, __) {
                    if (val.text.trim().isEmpty) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: SmartNetworkImage(
                        url: val.text.trim(),
                        height: 135,
                        width: double.infinity,
                        cacheWidth: 640,
                        borderRadius: BorderRadius.circular(14),
                      ),
                    );
                  },
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: imgCtrl,
                        decoration: const InputDecoration(
                          labelText: 'رابط صورة البانر *',
                          hintText: 'https://...',
                          prefixIcon: Icon(Icons.link_rounded, size: 18),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      onPressed: uploading
                          ? null
                          : () async {
                              setS(() => uploading = true);
                              final url =
                                  await ImageUploadService.pickAndUpload(
                                ctx,
                                prefix: 'banner',
                                bucket: 'section-images',
                              );
                              if (url != null) imgCtrl.text = url;
                              if (ctx.mounted) setS(() => uploading = false);
                            },
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 48),
                      ),
                      icon: uploading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.upload_rounded, size: 18),
                      label: const Text('رفع'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: badgeCtrl,
                  decoration: const InputDecoration(
                    labelText: 'شارة صغيرة أعلى العنوان',
                    prefixIcon: Icon(Icons.auto_awesome_rounded, size: 18),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'العنوان الرئيسي للبانر *',
                    hintText: 'مثال: عروض الصيف على الشاليهات والمنتجعات',
                    prefixIcon: Icon(Icons.title_rounded, size: 18),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: subCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'وصف مختصر (اختياري)',
                    prefixIcon: Icon(Icons.notes_rounded, size: 18),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      if (imgCtrl.text.trim().isEmpty ||
                          titleCtrl.text.trim().isEmpty) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(
                              content:
                                  Text('يرجى إضافة صورة وعنوان للبانر أولاً')),
                        );
                        return;
                      }
                      Navigator.pop(ctx, true);
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: TIColors.orangeDeep,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    icon: const Icon(Icons.save_rounded),
                    label: const Text('حفظ وإضافة للبانر المتحرك'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (ok == true) {
      final slide = HeroBannerSlide(
        id: 'bn_${DateTime.now().millisecondsSinceEpoch}',
        imageUrl: imgCtrl.text.trim(),
        badgeAr: badgeCtrl.text.trim(),
        badgeEn: badgeCtrl.text.trim(),
        titleAr: titleCtrl.text.trim(),
        titleEn: titleCtrl.text.trim(),
        subtitleAr: subCtrl.text.trim(),
        subtitleEn: subCtrl.text.trim(),
      );
      final next = List<HeroBannerSlide>.from(controls.heroBanners)..add(slide);
      await update(controls.copyWith(heroBanners: next));
      _snack('تمت إضافة البانر المتحرك بنجاح');
    }
  }

  Widget _controlCard({required String title, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Theme.of(context).dividerColor.withOpacity(0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  const TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5)),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }

  Widget _controlSwitch({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required bool value,
    required bool enabled,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      secondary: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: color.withOpacity(enabled ? 0.14 : 0.06),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: enabled ? color : Colors.grey, size: 20),
      ),
      title: Text(title,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 11.5)),
      value: value,
      onChanged: enabled ? onChanged : null,
    );
  }
}

/// شاشة إدارة العناصر داخل قسم مخصص مع رفع صور مضغوطة وسريعة
class AdminSectionItemsScreen extends StatefulWidget {
  final AppSection section;
  final SectionService service;

  const AdminSectionItemsScreen({
    super.key,
    required this.section,
    required this.service,
  });

  @override
  State<AdminSectionItemsScreen> createState() =>
      _AdminSectionItemsScreenState();
}

class _AdminSectionItemsScreenState extends State<AdminSectionItemsScreen> {
  List<SectionItem> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final prefs = context.read<AppState>().prefs;
    final list = await widget.service.fetchItems(prefs, widget.section.id);
    if (mounted) {
      setState(() {
        _items = list;
        _loading = false;
      });
    }
  }

  bool get _canAdd {
    final state = context.read<AppState>();
    final freshSec = state.customSections.firstWhere(
      (s) => s.id == widget.section.id,
      orElse: () => widget.section,
    );
    return state.additionControls.globalAddingEnabled && freshSec.allowAdding;
  }

  Future<void> _openItemForm({SectionItem? existing}) async {
    if (existing == null && !_canAdd) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الإضافة مقفلة حالياً لهذا القسم من إعدادات التحكم'),
        ),
      );
      return;
    }

    final state = context.read<AppState>();
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final cityCtrl = TextEditingController(text: existing?.city ?? '');
    final priceCtrl = TextEditingController(
      text: existing != null && existing.priceYer > 0
          ? existing.priceYer.toStringAsFixed(0)
          : '',
    );
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final imgCtrl = TextEditingController(text: existing?.imageUrl ?? '');
    bool isActive = existing?.isActive ??
        !state.additionControls.requireReviewBeforePublish;
    bool isFeatured = existing?.isFeatured ?? false;
    bool uploading = false;
    bool saving = false;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setS) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                18,
                18,
                18,
                MediaQuery.of(ctx).viewInsets.bottom + 18,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            existing == null
                                ? 'إضافة عنصر إلى «${widget.section.nameAr}»'
                                : 'تعديل العنصر',
                            style: const TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: imgCtrl,
                      builder: (_, val, __) {
                        final u = val.text.trim();
                        if (u.isEmpty) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: SmartNetworkImage(
                            url: u,
                            height: 140,
                            width: double.infinity,
                            cacheWidth: 640,
                            borderRadius: BorderRadius.circular(14),
                          ),
                        );
                      },
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: imgCtrl,
                            decoration: const InputDecoration(
                              labelText: 'رابط الصورة',
                              hintText: 'https://...',
                              prefixIcon: Icon(Icons.link_rounded, size: 18),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton.icon(
                          onPressed: uploading
                              ? null
                              : () async {
                                  setS(() => uploading = true);
                                  final url =
                                      await ImageUploadService.pickAndUpload(
                                    ctx,
                                    prefix: 'sec_${widget.section.id}',
                                    bucket: 'section-images',
                                  );
                                  if (url != null) imgCtrl.text = url;
                                  if (ctx.mounted) setS(() => uploading = false);
                                },
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 48),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          icon: uploading
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white),
                                )
                              : const Icon(Icons.upload_rounded, size: 18),
                          label: const Text('رفع'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'اسم العنصر *',
                        prefixIcon: Icon(Icons.label_outline_rounded),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: cityCtrl,
                            decoration: const InputDecoration(
                              labelText: 'المدينة / الموقع',
                              prefixIcon: Icon(Icons.location_on_outlined),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: priceCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'السعر (ر.ي)',
                              prefixIcon: Icon(Icons.payments_outlined),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'رقم التواصل / واتساب',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: descCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'الوصف والتفاصيل',
                        prefixIcon: Icon(Icons.description_outlined),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('منشور وظاهر للعملاء',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      value: isActive,
                      onChanged: (v) => setS(() => isActive = v),
                    ),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('تمييز العنصر (Featured)',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      value: isFeatured,
                      onChanged: (v) => setS(() => isFeatured = v),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: saving
                            ? null
                            : () async {
                                if (titleCtrl.text.trim().isEmpty) {
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                    const SnackBar(
                                        content: Text('يرجى إدخال اسم العنصر')),
                                  );
                                  return;
                                }
                                setS(() => saving = true);
                                final item = SectionItem(
                                  id: existing?.id ?? '',
                                  sectionId: widget.section.id,
                                  title: titleCtrl.text.trim(),
                                  city: cityCtrl.text.trim(),
                                  description: descCtrl.text.trim(),
                                  priceYer: double.tryParse(
                                          priceCtrl.text.replaceAll(',', '')) ??
                                      0,
                                  imageUrl: imgCtrl.text.trim(),
                                  phone: phoneCtrl.text.trim(),
                                  isActive: isActive,
                                  isFeatured: isFeatured,
                                  createdAt: existing?.createdAt,
                                );
                                if (existing == null) {
                                  await widget.service
                                      .createItem(state.prefs, item);
                                } else {
                                  await widget.service
                                      .updateItem(state.prefs, item);
                                }
                                if (ctx.mounted) Navigator.pop(ctx, true);
                              },
                        style: FilledButton.styleFrom(
                          backgroundColor: widget.section.color,
                          minimumSize: const Size.fromHeight(48),
                        ),
                        icon: saving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(Icons.save_rounded),
                        label: Text(existing == null ? 'إضافة العنصر' : 'حفظ'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (saved == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    final canAdd = _canAdd;
    return Scaffold(
      appBar: AppBar(
        title: Text('عناصر: ${widget.section.nameAr}'),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh_rounded)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openItemForm(),
        backgroundColor: canAdd ? widget.section.color : Colors.grey,
        foregroundColor: Colors.white,
        icon: Icon(canAdd ? Icons.add_rounded : Icons.lock_rounded),
        label: Text(canAdd ? 'إضافة عنصر' : 'الإضافة مقفلة'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(widget.section.iconData,
                            size: 48,
                            color: widget.section.color.withOpacity(0.7)),
                        const SizedBox(height: 10),
                        const Text('لا توجد عناصر في هذا القسم بعد',
                            style: TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 15)),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                  itemCount: _items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final item = _items[i];
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color:
                              Theme.of(context).dividerColor.withOpacity(0.5),
                        ),
                      ),
                      child: Row(
                        children: [
                          SmartNetworkImage(
                            url: item.imageUrl,
                            width: 72,
                            height: 72,
                            cacheWidth: 220,
                            borderRadius: BorderRadius.circular(12),
                            fallbackIcon: widget.section.iconData,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 14.5),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (item.city.isNotEmpty)
                                  Text(
                                    item.city,
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: Theme.of(context).hintColor),
                                  ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    if (item.priceYer > 0)
                                      Text(
                                        '${item.priceYer.toStringAsFixed(0)} ر.ي',
                                        style: TextStyle(
                                            color: widget.section.color,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 12.5),
                                      ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 7, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: (item.isActive
                                                ? TIColors.success
                                                : Colors.grey)
                                            .withOpacity(0.15),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        item.isActive ? 'منشور' : 'مسودة',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          color: item.isActive
                                              ? TIColors.success
                                              : Colors.grey,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => _openItemForm(existing: item),
                            icon: const Icon(Icons.edit_rounded, size: 20),
                          ),
                          IconButton(
                            onPressed: () async {
                              final prefs = context.read<AppState>().prefs;
                              await widget.service
                                  .deleteItem(prefs, widget.section.id, item.id);
                              _load();
                            },
                            icon: const Icon(Icons.delete_outline_rounded,
                                color: TIColors.danger, size: 20),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
