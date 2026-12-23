import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/database/app_database.dart';
import '../../core/database/term_models.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/ltr_medical_text.dart';

class RootExplorerScreen extends ConsumerStatefulWidget {
  const RootExplorerScreen({super.key});

  @override
  ConsumerState<RootExplorerScreen> createState() => _RootExplorerScreenState();
}

class _RootExplorerScreenState extends ConsumerState<RootExplorerScreen> {
  String _filterType = 'all';

  Future<List<RootPart>> _loadRoots() async {
    final terms = await ref.read(appDatabaseProvider).getAllTerms();
    final map = <String, RootPart>{};
    for (final t in terms) {
      for (final p in RootPart.parseList(t.rootsJson)) {
        final key = '${p.type}:${p.part}';
        map.putIfAbsent(key, () => p);
      }
    }
    final list = map.values.toList()..sort((a, b) => a.part.compareTo(b.part));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      appBar: AppBar(title: Text(l10n.rootExplorer)),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: ['all', 'prefix', 'root', 'suffix'].map((type) {
                return Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    label: Text(type.toUpperCase()),
                    selected: _filterType == type,
                    onSelected: (_) => setState(() => _filterType = type),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<RootPart>>(
              future: _loadRoots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final items = snapshot.data!.where((r) {
                  if (_filterType == 'all') return true;
                  return r.type == _filterType;
                }).toList();

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, idx) {
                    final item = items[idx];
                    final color = AppColors.rootTypeColor(item.type);
                    return Card(
                      child: ListTile(
                        leading: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: LtrMedicalText(
                            item.part,
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        title: Text(isAr ? item.meaningAr : item.meaningEn),
                        subtitle: Text(item.type),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
