/// Travixo — شاشة إدارة المنتجعات والاستراحات
/// تسجيل الدخول للوحة: DeveloperDashboard → تبويب الكتالوج → بطاقة المنتجعات
/// تتبع نفس أنماط admin_crud_screens.dart (ألوان TIColors، رسائل عربية،
/// رفع صور من الجهاز عبر image_picker إلى Supabase Storage).

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../data/resort_model.dart';
import '../services/image_upload_service.dart';
import '../services/resort_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

// ==================== أدوات مساعدة عامة ====================

/// تنسيق الأرقام بفواصل الآلاف (بدون اعتماديات إضافية)
String _fmt(num n) {
  final s = n.truncate().toString();
  final sb = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    sb.write(s[i]);
    final rem = s.length - i - 1;
    if (rem > 0 && rem % 3 == 0) sb.write(',');
  }
  return sb.toString();
}

void _snack(BuildContext context, String msg) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
}

InputDecoration _dec(String label, IconData icon) => InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, size: 20),
      isDense: true,
      border:
          OutlineInputBorder(borderRadius: BorderRadius.circular(TIRadius.small)),
    );

// ==================== الشاشة الرئيسية: قائمة المنتجعات ====================

class AdminResortsScreen extends StatefulWidget {
  const AdminResortsScreen({super.key});

  @override
  State<AdminResortsScreen> createState() => _AdminResortsScreenState();
}

class _AdminResortsScreenState extends State<AdminResortsScreen> {
  final ResortService _service = ResortService();
  final TextEditingController _searchCtrl = TextEditingController();

  List<Resort> _items = [];
  bool _loading = true;
  String? _error;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await _service.fetchResorts();
      if (!mounted) return;
      setState(() {
        _items = items;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  List<Resort> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _items;
    return _items
        .where((r) =>
            r.name.toLowerCase().contains(q) ||
            r.city.toLowerCase().contains(q))
        .toList();
  }

  Future<void> _toggleActive(Resort r) async {
    try {
      await _service.toggleResortActive(r.id, !r.isActive);
      if (!mounted) return;
      setState(() {
        _items = _items
            .map((x) => x.id == r.id ? x.copyWith(isActive: !r.isActive) : x)
            .toList();
      });
    } catch (e) {
      if (!mounted) return;
      _snack(context, 'تعذر تغيير حالة الظهور: $e');
    }
  }

  Future<void> _toggleFeatured(Resort r) async {
    try {
      await _service.toggleResortFeatured(r.id, !r.isFeatured);
      if (!mounted) return;
      setState(() {
        _items = _items
            .map((x) => x.id == r.id ? x.copyWith(isFeatured: !r.isFeatured) : x)
            .toList();
      });
    } catch (e) {
      if (!mounted) return;
      _snack(context, 'تعذر تغيير حالة التمييز: $e');
    }
  }

  Future<void> _confirmDelete(Resort r) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('حذف منتجع'),
        content: Text(
            'سيتم حذف «${r.name}» وكل وحداته نهائياً. هل أنت متأكد؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: TIColors.danger),
            onPressed: () => Navigator.pop(d, true),
            child: const Text('حذف نهائي'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await _service.deleteResort(r.id, name: r.name);
      if (!mounted) return;
      _snack(context, 'تم الحذف بنجاح');
      _load();
    } catch (e) {
      if (!mounted) return;
      _snack(context, 'فشل الحذف: $e');
    }
  }

  Future<void> _openForm([Resort? resort]) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => ResortFormScreen(resort: resort)),
    );
    if (changed == true) _load();
  }

  Future<void> _openUnits(Resort resort) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ResortUnitsScreen(resort: resort)),
    );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final items = _filtered;
    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة المنتجعات والاستراحات'),
        actions: [
          IconButton(
            onPressed: _load,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'تحديث',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          final allowed =
              AppState.instance?.additionControls.canAddResorts ?? true;
          if (!allowed) {
            _snack(context, 'إضافة المنتجعات مقفلة حالياً من «التحكم بالإضافة»');
            return;
          }
          _openForm();
        },
        icon: Icon((AppState.instance?.additionControls.canAddResorts ?? true)
            ? Icons.add_rounded
            : Icons.lock_rounded),
        label: Text((AppState.instance?.additionControls.canAddResorts ?? true)
            ? 'إضافة منتجع'
            : 'الإضافة مقفلة'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _ErrorView(error: _error!, onRetry: _load)
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 100),
                    children: [
                      TextField(
                        controller: _searchCtrl,
                        onChanged: (v) => setState(() => _query = v),
                        decoration: _dec('بحث بالاسم أو المدينة...',
                            Icons.search_rounded),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${items.length} منتجع مسجل',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 8),
                      if (items.isEmpty)
                        _EmptyView(onAdd: () => _openForm()),
                      for (final r in items)
                        _ResortCard(
                          resort: r,
                          onEdit: () => _openForm(r),
                          onUnits: () => _openUnits(r),
                          onDelete: () => _confirmDelete(r),
                          onToggleActive: () => _toggleActive(r),
                          onToggleFeatured: () => _toggleFeatured(r),
                        ),
                    ],
                  ),
                ),
    );
  }
}

// ==================== بطاقة منتجع ====================

class _ResortCard extends StatelessWidget {
  final Resort resort;
  final VoidCallback onEdit;
  final VoidCallback onUnits;
  final VoidCallback onDelete;
  final VoidCallback onToggleActive;
  final VoidCallback onToggleFeatured;

  const _ResortCard({
    required this.resort,
    required this.onEdit,
    required this.onUnits,
    required this.onDelete,
    required this.onToggleActive,
    required this.onToggleFeatured,
  });

  @override
  Widget build(BuildContext context) {
    final r = resort;
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TIRadius.card),
        side: BorderSide(color: theme.dividerColor.withOpacity(.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(TIRadius.small),
                  child: r.coverImage != null
                      ? Image.network(
                          r.coverImage!,
                          width: 64,
                          height: 64,
                          fit: BoxFit.cover,
                  cacheWidth: 640,
                  filterQuality: FilterQuality.medium,
                          errorBuilder: (_, __, ___) => _imgFallback(theme),
                        )
                      : _imgFallback(theme),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              r.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          if (r.isFeatured) ...[
                            const SizedBox(width: 4),
                            const Icon(Icons.star_rounded,
                                size: 16, color: TIColors.warning),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          if (r.city.isNotEmpty)
                            _chip(context, Icons.location_on_outlined, r.city),
                          if (r.priceFrom > 0)
                            _chip(context, Icons.payments_outlined,
                                'من ${_fmt(r.priceFrom)} ر.ي'),
                        ],
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: r.isActive,
                  activeColor: TIColors.success,
                  onChanged: (_) => onToggleActive(),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: onUnits,
                  icon: const Icon(Icons.deck_rounded, size: 18),
                  label: const Text('الوحدات'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 34),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: onToggleFeatured,
                  icon: Icon(
                    r.isFeatured
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    color: r.isFeatured ? TIColors.warning : null,
                    size: 22,
                  ),
                  tooltip: r.isFeatured ? 'إلغاء التمييز' : 'تمييز',
                  visualDensity: VisualDensity.compact,
                ),
                IconButton(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 22),
                  tooltip: 'تعديل',
                  visualDensity: VisualDensity.compact,
                ),
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline,
                      color: TIColors.danger, size: 22),
                  tooltip: 'حذف',
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _imgFallback(ThemeData theme) => Container(
        width: 64,
        height: 64,
        color: theme.colorScheme.onSurface.withOpacity(.06),
        child: const Icon(Icons.image_outlined),
      );

  Widget _chip(BuildContext context, IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: TIColors.cardResorts.withOpacity(.10),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: TIColors.cardResorts),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              color: TIColors.cardResorts,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== نافذتا الفراغ والخطأ ====================

class _EmptyView extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyView({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Column(
          children: [
            Icon(Icons.beach_access_rounded,
                size: 64, color: TIColors.cardResorts.withOpacity(.4)),
            const SizedBox(height: 12),
            const Text('لا توجد منتجعات بعد'),
            const SizedBox(height: 4),
            Text(
              'أضف أول منتجع أو استراحة للبدء',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_business_rounded),
              label: const Text('إضافة منتجع'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;
  const _ErrorView({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded,
                size: 56, color: TIColors.danger),
            const SizedBox(height: 12),
            const Text('تعذر تحميل المنتجعات'),
            const SizedBox(height: 8),
            Text(
              error,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== شاشة إضافة/تعديل منتجع ====================

class ResortFormScreen extends StatefulWidget {
  final Resort? resort;
  const ResortFormScreen({super.key, this.resort});

  @override
  State<ResortFormScreen> createState() => _ResortFormScreenState();
}

class _ResortFormScreenState extends State<ResortFormScreen> {
  final ResortService _service = ResortService();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _whatsappCtrl;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _ratingCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _amenitiesCtrl;
  late final TextEditingController _urlCtrl;

  List<String> _images = [];
  List<XFile> _newFiles = [];
  bool _isActive = true;
  bool _isFeatured = false;
  bool _saving = false;

  bool get _isEdit => widget.resort != null;

  @override
  void initState() {
    super.initState();
    final r = widget.resort;
    _nameCtrl = TextEditingController(text: r?.name ?? '');
    _cityCtrl = TextEditingController(text: r?.city ?? '');
    _phoneCtrl = TextEditingController(text: r?.phone ?? '');
    _whatsappCtrl = TextEditingController(text: r?.whatsapp ?? '');
    _locationCtrl = TextEditingController(text: r?.location ?? '');
    _priceCtrl = TextEditingController(
        text: r != null && r.priceFrom > 0 ? _fmt(r.priceFrom) : '');
    _ratingCtrl = TextEditingController(
        text: r != null && r.rating > 0 ? r.rating.toString() : '');
    _descCtrl = TextEditingController(text: r?.description ?? '');
    _amenitiesCtrl =
        TextEditingController(text: r?.amenities.join('، ') ?? '');
    _urlCtrl = TextEditingController();
    _images = List<String>.from(r?.images ?? const []);
    _isActive = r?.isActive ?? true;
    _isFeatured = r?.isFeatured ?? false;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _cityCtrl.dispose();
    _phoneCtrl.dispose();
    _whatsappCtrl.dispose();
    _locationCtrl.dispose();
    _priceCtrl.dispose();
    _ratingCtrl.dispose();
    _descCtrl.dispose();
    _amenitiesCtrl.dispose();
    _urlCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFromDevice() async {
    try {
      final picked = await ImageUploadService.pickCompressedImage(
        source: ImageSource.gallery,
      );
      if (picked == null || !mounted) return;
      setState(() => _newFiles.add(picked));
    } catch (e) {
      if (!mounted) return;
      _snack(context, 'تعذر اختيار الصورة: $e');
    }
  }

  Future<void> _addUrl() async {
    final url = await showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('إضافة رابط صورة'),
        content: TextField(
          controller: _urlCtrl,
          autofocus: true,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(hintText: 'https://...'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(d, _urlCtrl.text.trim()),
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
    if (url == null || url.isEmpty || !mounted) return;
    _urlCtrl.clear();
    setState(() => _images.add(url));
  }

  double _parsePrice(String s) {
    final v = double.tryParse(s.replaceAll(',', '').trim());
    return v ?? 0;
  }

  List<String> _splitAmenities(String s) => s
      .split(RegExp('[،,]'))
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final resort = Resort(
        id: widget.resort?.id ?? '',
        name: _nameCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        city: _cityCtrl.text.trim(),
        location: _locationCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        whatsapp: _whatsappCtrl.text.trim(),
        priceFrom: _parsePrice(_priceCtrl.text),
        images: _images,
        amenities: _splitAmenities(_amenitiesCtrl.text),
        isActive: _isActive,
        isFeatured: _isFeatured,
        rating: double.tryParse(_ratingCtrl.text.trim()) ?? 0,
      );

      String id;
      if (_isEdit) {
        id = widget.resort!.id;
        await _service.updateResort(id, resort);
      } else {
        final created = await _service.createResort(resort);
        id = created.id;
      }

      // رفع الصور المختارة من الجهاز إلى Storage ثم حفظ روابطها
      if (_newFiles.isNotEmpty) {
        final urls = List<String>.from(_images);
        for (final f in _newFiles) {
          final bytes = await f.readAsBytes();
          final url = await _service.uploadImage(resortId: id, bytes: bytes);
          urls.add(url);
        }
        await _service.updateResort(id, resort.copyWith(images: urls));
      }

      if (!mounted) return;
      _snack(context, _isEdit ? 'تم تحديث المنتجع بنجاح' : 'تم إضافة المنتجع بنجاح');
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      _snack(context, 'فشل الحفظ: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'تعديل منتجع' : 'إضافة منتجع جديد'),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: _saving ? null : _save,
            style: FilledButton.styleFrom(
              backgroundColor: TIColors.cardResorts,
              minimumSize: const Size.fromHeight(48),
            ),
            child: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                : Text(
                    _isEdit ? 'حفظ التعديلات' : 'إضافة المنتجع',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration:
                  _dec('اسم المنتجع / الاستراحة *', Icons.storefront_rounded),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'الاسم مطلوب' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _cityCtrl,
                    decoration: _dec('المدينة', Icons.location_city_rounded),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _phoneCtrl,
                    decoration: _dec('الهاتف', Icons.phone_rounded),
                    keyboardType: TextInputType.phone,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _whatsappCtrl,
                    decoration: _dec('واتساب (اختياري)', Icons.chat_rounded),
                    keyboardType: TextInputType.phone,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _priceCtrl,
                    decoration: _dec('السعر من (ر.ي)', Icons.payments_rounded),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _locationCtrl,
                    decoration: _dec('تفاصيل الموقع', Icons.place_rounded),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _ratingCtrl,
                    decoration: _dec('التقييم 0-5', Icons.star_rounded),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _amenitiesCtrl,
              decoration: _dec(
                'المميزات (افصل بينها بفاصلة)',
                Icons.checklist_rounded,
              ).copyWith(
                helperText: 'مثال: مسبح، قاعات أفراح، واي فاي، مواقف',
                helperMaxLines: 2,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descCtrl,
              decoration: _dec('الوصف', Icons.description_rounded),
              maxLines: 3,
            ),
            const SizedBox(height: 4),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('ظاهر للعملاء'),
              subtitle: const Text('عند الإيقاف يختفي من الواجهة'),
              value: _isActive,
              onChanged: (v) => setState(() => _isActive = v),
              activeColor: TIColors.success,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('منتجع مميز'),
              subtitle: const Text('يظهر بعلامة نجمة في الواجهة'),
              value: _isFeatured,
              onChanged: (v) => setState(() => _isFeatured = v),
              activeColor: TIColors.warning,
            ),
            const SizedBox(height: 8),
            _ImagesSection(
              images: _images,
              newFiles: _newFiles,
              onPick: _pickFromDevice,
              onAddUrl: _addUrl,
              onRemoveUrl: (i) => setState(() => _images.removeAt(i)),
              onRemoveFile: (i) => setState(() => _newFiles.removeAt(i)),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== قسم الصور في النموذج ====================

class _ImagesSection extends StatelessWidget {
  final List<String> images;
  final List<XFile> newFiles;
  final VoidCallback onPick;
  final VoidCallback onAddUrl;
  final void Function(int index) onRemoveUrl;
  final void Function(int index) onRemoveFile;

  const _ImagesSection({
    required this.images,
    required this.newFiles,
    required this.onPick,
    required this.onAddUrl,
    required this.onRemoveUrl,
    required this.onRemoveFile,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('الصور', style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        Text(
          'ارفع صوراً من جهازك أو الصق رابط صورة جاهزة',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (int i = 0; i < images.length; i++)
              _thumb(
                theme,
                Image.network(
                  images[i],
                  width: 84,
                  height: 84,
                  fit: BoxFit.cover,
                  cacheWidth: 640,
                  filterQuality: FilterQuality.medium,
                  errorBuilder: (_, __, ___) => SizedBox(
                    width: 84,
                    height: 84,
                    child: Icon(Icons.broken_image_outlined,
                        color: TIColors.danger),
                  ),
                ),
                () => onRemoveUrl(i),
              ),
            for (int i = 0; i < newFiles.length; i++)
              _thumb(
                theme,
                Container(
                  width: 84,
                  height: 84,
                  color: TIColors.cardResorts.withOpacity(.12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.image_rounded,
                          color: TIColors.cardResorts),
                      const SizedBox(height: 4),
                      Text(
                        'جديدة ${i + 1}',
                        style: const TextStyle(
                            fontSize: 10, color: TIColors.cardResorts),
                      ),
                    ],
                  ),
                ),
                () => onRemoveFile(i),
              ),
            _addBtn(
              theme,
              Icons.photo_library_rounded,
              'من الجهاز',
              onPick,
            ),
            _addBtn(theme, Icons.link_rounded, 'رابط', onAddUrl),
          ],
        ),
      ],
    );
  }

  Widget _thumb(ThemeData theme, Widget child, VoidCallback onRemove) =>
      Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(TIRadius.small),
            child: child,
          ),
          Positioned(
            top: 0,
            left: 0,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: TIColors.danger,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(TIRadius.small),
                    bottomRight: Radius.circular(TIRadius.small),
                  ),
                ),
                child: const Icon(Icons.close_rounded,
                    size: 14, color: Colors.white),
              ),
            ),
          ),
        ],
      );

  Widget _addBtn(
      ThemeData theme, IconData icon, String label, VoidCallback onTap) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(TIRadius.small),
        child: Container(
          width: 84,
          height: 84,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(TIRadius.small),
            border: Border.all(
              color: theme.dividerColor,
              strokeAlign: BorderSide.strokeAlignInside,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: TIColors.cardResorts),
              const SizedBox(height: 4),
              Text(label,
                  style:
                      const TextStyle(fontSize: 11, color: TIColors.cardResorts)),
            ],
          ),
        ),
      );
}

// ==================== شاشة وحدات منتجع ====================

class ResortUnitsScreen extends StatefulWidget {
  final Resort resort;
  const ResortUnitsScreen({super.key, required this.resort});

  @override
  State<ResortUnitsScreen> createState() => _ResortUnitsScreenState();
}

class _ResortUnitsScreenState extends State<ResortUnitsScreen> {
  final ResortService _service = ResortService();
  List<ResortUnit> _units = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final units = await _service.fetchUnits(widget.resort.id);
      if (!mounted) return;
      setState(() {
        _units = units;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _openForm([ResortUnit? unit]) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => UnitFormScreen(resortId: widget.resort.id, unit: unit),
      ),
    );
    if (changed == true) _load();
  }

  Future<void> _toggleAvailable(ResortUnit u) async {
    try {
      await _service.toggleUnitAvailable(u.id, !u.isAvailable);
      if (!mounted) return;
      setState(() {
        _units = _units
            .map((x) =>
                x.id == u.id ? x.copyWith(isAvailable: !u.isAvailable) : x)
            .toList();
      });
    } catch (e) {
      if (!mounted) return;
      _snack(context, 'تعذر تغيير حالة التوفر: $e');
    }
  }

  Future<void> _confirmDelete(ResortUnit u) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('حذف وحدة'),
        content: Text('هل أنت متأكد من حذف «${u.name}»؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: TIColors.danger),
            onPressed: () => Navigator.pop(d, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await _service.deleteUnit(u.id, name: u.name);
      if (!mounted) return;
      _snack(context, 'تم حذف الوحدة');
      _load();
    } catch (e) {
      if (!mounted) return;
      _snack(context, 'فشل الحذف: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text('وحدات: ${widget.resort.name}')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('إضافة وحدة'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _ErrorView(error: _error!, onRetry: _load)
              : RefreshIndicator(
                  onRefresh: _load,
                  child: _units.isEmpty
                      ? ListView(
                          children: [
                            SizedBox(
                              height: MediaQuery.of(context).size.height * .6,
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.meeting_room_rounded,
                                        size: 56,
                                        color: TIColors.cardResorts
                                            .withOpacity(.4)),
                                    const SizedBox(height: 12),
                                    const Text('لا توجد وحدات لهذا المنتجع'),
                                    const SizedBox(height: 16),
                                    OutlinedButton.icon(
                                      onPressed: () => _openForm(),
                                      icon: const Icon(Icons.add_rounded),
                                      label: const Text('إضافة أول وحدة'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        )
                      : ListView.separated(
                          padding:
                              const EdgeInsets.fromLTRB(12, 12, 12, 100),
                          itemCount: _units.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (_, i) {
                            final u = _units[i];
                            return Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                borderRadius:
                                    BorderRadius.circular(TIRadius.card),
                                border: Border.all(
                                    color:
                                        theme.dividerColor.withOpacity(.5)),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 22,
                                    backgroundColor:
                                        TIColors.cardResorts.withOpacity(.12),
                                    child: const Icon(Icons.deck_rounded,
                                        color: TIColors.cardResorts),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          u.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(height: 4),
                                        Wrap(
                                          spacing: 6,
                                          runSpacing: 4,
                                          children: [
                                            _unitChip(
                                                Icons.category_rounded,
                                                u.typeLabel),
                                            _unitChip(Icons.group_rounded,
                                                'يتسع ${u.capacity}'),
                                            if (u.bedrooms > 0)
                                              _unitChip(Icons.bed_rounded,
                                                  '${u.bedrooms} غرف'),
                                            if (u.pricePerNight > 0)
                                              _unitChip(
                                                  Icons.payments_outlined,
                                                  '${_fmt(u.pricePerNight)} ر.ي/ليلة'),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    children: [
                                      Switch(
                                        value: u.isAvailable,
                                        activeColor: TIColors.success,
                                        onChanged: (_) =>
                                            _toggleAvailable(u),
                                      ),
                                      const Text('متاحة',
                                          style: TextStyle(fontSize: 10)),
                                    ],
                                  ),
                                  IconButton(
                                    onPressed: () => _openForm(u),
                                    icon: const Icon(Icons.edit_outlined,
                                        size: 20),
                                    tooltip: 'تعديل',
                                    visualDensity: VisualDensity.compact,
                                  ),
                                  IconButton(
                                    onPressed: () => _confirmDelete(u),
                                    icon: const Icon(Icons.delete_outline,
                                        color: TIColors.danger, size: 20),
                                    tooltip: 'حذف',
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
    );
  }

  Widget _unitChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: TIColors.cardResorts.withOpacity(.10),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: TIColors.cardResorts),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              color: TIColors.cardResorts,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== شاشة إضافة/تعديل وحدة ====================

class UnitFormScreen extends StatefulWidget {
  final String resortId;
  final ResortUnit? unit;
  const UnitFormScreen({super.key, required this.resortId, this.unit});

  @override
  State<UnitFormScreen> createState() => _UnitFormScreenState();
}

class _UnitFormScreenState extends State<UnitFormScreen> {
  final ResortService _service = ResortService();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _capacityCtrl;
  late final TextEditingController _bedroomsCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _descCtrl;

  late String _unitType;
  bool _isAvailable = true;
  bool _saving = false;

  bool get _isEdit => widget.unit != null;

  @override
  void initState() {
    super.initState();
    final u = widget.unit;
    _nameCtrl = TextEditingController(text: u?.name ?? '');
    _capacityCtrl =
        TextEditingController(text: u != null ? u.capacity.toString() : '2');
    _bedroomsCtrl =
        TextEditingController(text: u != null ? u.bedrooms.toString() : '1');
    _priceCtrl = TextEditingController(
        text: u != null && u.pricePerNight > 0
            ? _fmt(u.pricePerNight)
            : '');
    _descCtrl = TextEditingController(text: u?.description ?? '');
    _unitType = u?.unitType ?? 'room';
    _isAvailable = u?.isAvailable ?? true;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _capacityCtrl.dispose();
    _bedroomsCtrl.dispose();
    _priceCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  double _parsePrice(String s) {
    final v = double.tryParse(s.replaceAll(',', '').trim());
    return v ?? 0;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final unit = ResortUnit(
        id: widget.unit?.id ?? '',
        resortId: widget.resortId,
        name: _nameCtrl.text.trim(),
        unitType: _unitType,
        capacity: int.tryParse(_capacityCtrl.text.trim()) ?? 2,
        bedrooms: int.tryParse(_bedroomsCtrl.text.trim()) ?? 0,
        pricePerNight: _parsePrice(_priceCtrl.text),
        description: _descCtrl.text.trim(),
        isAvailable: _isAvailable,
      );
      if (_isEdit) {
        await _service.updateUnit(widget.unit!.id, unit);
      } else {
        await _service.createUnit(unit);
      }
      if (!mounted) return;
      _snack(context, _isEdit ? 'تم تحديث الوحدة' : 'تم إضافة الوحدة');
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      _snack(context, 'فشل الحفظ: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'تعديل وحدة' : 'إضافة وحدة')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: _saving ? null : _save,
            style: FilledButton.styleFrom(
              backgroundColor: TIColors.cardResorts,
              minimumSize: const Size.fromHeight(48),
            ),
            child: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                : Text(
                    _isEdit ? 'حفظ التعديلات' : 'إضافة الوحدة',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: _dec('اسم الوحدة *', Icons.meeting_room_rounded),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'الاسم مطلوب' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _unitType,
              decoration: _dec('نوع الوحدة', Icons.category_rounded),
              items: ResortUnit.typeLabels.entries
                  .map((e) => DropdownMenuItem<String>(
                        value: e.key,
                        child: Text(e.value),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _unitType = v ?? 'room'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _capacityCtrl,
                    decoration: _dec('السعة (أشخاص)', Icons.group_rounded),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _bedroomsCtrl,
                    decoration: _dec('غرف النوم', Icons.bed_rounded),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _priceCtrl,
              decoration:
                  _dec('السعر لكل ليلة (ر.ي)', Icons.payments_rounded),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descCtrl,
              decoration: _dec('الوصف', Icons.description_rounded),
              maxLines: 3,
            ),
            const SizedBox(height: 4),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('متاحة للحجز'),
              value: _isAvailable,
              onChanged: (v) => setState(() => _isAvailable = v),
              activeColor: TIColors.success,
            ),
          ],
        ),
      ),
    );
  }
}
