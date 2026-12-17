import 'package:flutter/material.dart';

import '../data/resort_model.dart';
import '../l10n/app_localizations.dart';
import '../services/resort_service.dart';
import '../theme/app_theme.dart';
import '../widgets/smart_network_image.dart';

/// شاشة عرض المنتجعات والاستراحات للعملاء (مربوطة مباشرة بجدول resorts في Supabase)
class ResortsPublicScreen extends StatefulWidget {
  const ResortsPublicScreen({super.key});

  @override
  State<ResortsPublicScreen> createState() => _ResortsPublicScreenState();
}

class _ResortsPublicScreenState extends State<ResortsPublicScreen> {
  final ResortService _service = ResortService();
  final TextEditingController _searchCtrl = TextEditingController();
  List<Resort> _resorts = [];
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
    try {
      final all = await _service.fetchResorts();
      if (mounted) {
        setState(() {
          _resorts = all.where((r) => r.isActive).toList();
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final filtered = _resorts.where((r) {
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return r.name.toLowerCase().contains(q) ||
          r.city.toLowerCase().contains(q) ||
          r.description.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l.isArabic ? 'منتجعات واستراحات' : 'Resorts & Lounges'),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh_rounded)),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v.trim()),
              decoration: InputDecoration(
                hintText: l.isArabic
                    ? 'ابحث عن منتجع أو مدينة...'
                    : 'Search resorts or city...',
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
                              ? 'لا توجد منتجعات مضافة حالياً — أضفها من لوحة المطور'
                              : 'No resorts available yet',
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
                            final r = filtered[i];
                            final cover =
                                r.images.isNotEmpty ? r.images.first : '';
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
                                    url: cover,
                                    height: 170,
                                    width: double.infinity,
                                    cacheWidth: 720,
                                    fallbackIcon: Icons.pool_rounded,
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
                                                r.name,
                                                style: const TextStyle(
                                                  fontSize: 15.5,
                                                  fontWeight: FontWeight.w900,
                                                ),
                                              ),
                                            ),
                                            if (r.rating > 0) ...[
                                              const Icon(Icons.star,
                                                  size: 16,
                                                  color: TIColors.gold),
                                              const SizedBox(width: 3),
                                              Text(
                                                r.rating.toStringAsFixed(1),
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  color: TIColors.gold,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                        if (r.city.isNotEmpty) ...[
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              Icon(Icons.location_on_outlined,
                                                  size: 14,
                                                  color: Theme.of(context)
                                                      .hintColor),
                                              const SizedBox(width: 4),
                                              Text(
                                                r.city,
                                                style: TextStyle(
                                                  fontSize: 12.5,
                                                  color: Theme.of(context)
                                                      .hintColor,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                        if (r.description.isNotEmpty) ...[
                                          const SizedBox(height: 8),
                                          Text(
                                            r.description,
                                            maxLines: 3,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                                fontSize: 13, height: 1.45),
                                          ),
                                        ],
                                        if (r.amenities.isNotEmpty) ...[
                                          const SizedBox(height: 8),
                                          Wrap(
                                            spacing: 6,
                                            runSpacing: 6,
                                            children: r.amenities
                                                .take(5)
                                                .map((a) => Container(
                                                      padding:
                                                          const EdgeInsets
                                                              .symmetric(
                                                              horizontal: 8,
                                                              vertical: 3),
                                                      decoration: BoxDecoration(
                                                        color: TIColors
                                                            .cardResorts
                                                            .withOpacity(0.12),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(999),
                                                      ),
                                                      child: Text(
                                                        a,
                                                        style: const TextStyle(
                                                          fontSize: 11,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: TIColors
                                                              .cardResorts,
                                                        ),
                                                      ),
                                                    ))
                                                .toList(),
                                          ),
                                        ],
                                        const SizedBox(height: 10),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            if (r.priceFrom > 0)
                                              Text(
                                                '${l.isArabic ? 'يبدأ من' : 'From'} ${l.money(r.priceFrom)}',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w900,
                                                  color: TIColors.orangeDeep,
                                                ),
                                              ),
                                            if (r.phone.isNotEmpty)
                                              Row(
                                                children: [
                                                  const Icon(
                                                      Icons.phone_rounded,
                                                      size: 15,
                                                      color:
                                                          TIColors.cardResorts),
                                                  const SizedBox(width: 4),
                                                  SelectableText(
                                                    r.phone,
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color:
                                                          TIColors.cardResorts,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                          ],
                                        ),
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
