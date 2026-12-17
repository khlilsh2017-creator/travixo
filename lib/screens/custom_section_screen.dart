import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/section_model.dart';
import '../l10n/app_localizations.dart';
import '../services/section_service.dart';
import '../state/app_state.dart';
import '../widgets/smart_network_image.dart';

/// شاشة عرض عناصر أي قسم مخصص للعملاء عند النقر عليه من الشاشة الرئيسية
class CustomSectionScreen extends StatefulWidget {
  final AppSection section;
  const CustomSectionScreen({super.key, required this.section});

  @override
  State<CustomSectionScreen> createState() => _CustomSectionScreenState();
}

class _CustomSectionScreenState extends State<CustomSectionScreen> {
  final SectionService _service = SectionService();
  final TextEditingController _searchCtrl = TextEditingController();
  List<SectionItem> _items = [];
  bool _loading = true;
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
    setState(() => _loading = true);
    final prefs = context.read<AppState>().prefs;
    final all = await _service.fetchItems(prefs, widget.section.id);
    if (mounted) {
      setState(() {
        _items = all.where((e) => e.isActive).toList();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final filtered = _items.where((it) {
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return it.title.toLowerCase().contains(q) ||
          it.city.toLowerCase().contains(q) ||
          it.description.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.section.title(l.isArabic)),
      ),
      body: Column(
        children: [
          if (widget.section.description.isNotEmpty)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: widget.section.color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Icon(widget.section.iconData,
                      color: widget.section.color, size: 24),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.section.description,
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v.trim()),
              decoration: InputDecoration(
                hintText: l.isArabic ? 'ابحث داخل القسم...' : 'Search...',
                prefixIcon: const Icon(Icons.search_rounded),
                isDense: true,
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? Center(
                        child: Text(
                          l.isArabic
                              ? 'لا توجد عناصر متاحة في هذا القسم حالياً'
                              : 'No items available yet',
                          style: TextStyle(color: Theme.of(context).hintColor),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _load,
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (_, i) {
                            final item = filtered[i];
                            return Container(
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: Theme.of(context)
                                      .dividerColor
                                      .withOpacity(0.5),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SmartNetworkImage(
                                    url: item.imageUrl,
                                    height: 165,
                                    width: double.infinity,
                                    cacheWidth: 720,
                                    fallbackIcon: widget.section.iconData,
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                item.title,
                                                style: const TextStyle(
                                                  fontSize: 15.5,
                                                  fontWeight: FontWeight.w900,
                                                ),
                                              ),
                                            ),
                                            if (item.priceYer > 0)
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 10,
                                                        vertical: 4),
                                                decoration: BoxDecoration(
                                                  color: widget.section.color
                                                      .withOpacity(0.14),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          999),
                                                ),
                                                child: Text(
                                                  l.money(item.priceYer),
                                                  style: TextStyle(
                                                    color: widget.section.color,
                                                    fontWeight: FontWeight.w900,
                                                    fontSize: 12.5,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                        if (item.city.isNotEmpty) ...[
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              Icon(Icons.location_on_outlined,
                                                  size: 14,
                                                  color: Theme.of(context)
                                                      .hintColor),
                                              const SizedBox(width: 4),
                                              Text(
                                                item.city,
                                                style: TextStyle(
                                                  fontSize: 12.5,
                                                  color: Theme.of(context)
                                                      .hintColor,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                        if (item.description.isNotEmpty) ...[
                                          const SizedBox(height: 8),
                                          Text(
                                            item.description,
                                            style: const TextStyle(
                                                fontSize: 13, height: 1.45),
                                          ),
                                        ],
                                        if (item.phone.isNotEmpty) ...[
                                          const SizedBox(height: 10),
                                          Row(
                                            children: [
                                              Icon(Icons.phone_rounded,
                                                  size: 15,
                                                  color: widget.section.color),
                                              const SizedBox(width: 6),
                                              SelectableText(
                                                item.phone,
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  color: widget.section.color,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
