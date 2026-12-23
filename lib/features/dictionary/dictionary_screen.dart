import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/ltr_medical_text.dart';
import '../path/path_providers.dart';
import '../review/review_providers.dart';
import 'dictionary_providers.dart';

class DictionaryScreen extends ConsumerStatefulWidget {
  const DictionaryScreen({super.key});

  @override
  ConsumerState<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends ConsumerState<DictionaryScreen> {
  final TextEditingController _search = TextEditingController();
  int? _unitFilter;
  bool _bookmarkedOnly = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final termsAsync = ref.watch(allTermsFutureProvider);
    final units = ref.watch(unitsStreamProvider).valueOrNull ?? const [];
    final progress = ref.watch(allProgressProvider).valueOrNull ?? const [];
    final bookmarkedIds =
        progress.where((p) => p.isBookmarked).map((p) => p.termId).toSet();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navDictionary),
        actions: [
          IconButton(
            tooltip: l10n.customDecks,
            icon: const Icon(Symbols.folder_special_rounded),
            onPressed: () => context.push('/decks'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: l10n.searchTermsHint,
                prefixIcon: const Icon(Symbols.search_rounded),
                suffixIcon: _search.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Symbols.close_rounded),
                        onPressed: () {
                          _search.clear();
                          setState(() {});
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                filled: true,
                isDense: true,
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: FilterChip(
                    label: Text(l10n.bookmarkedOnly),
                    selected: _bookmarkedOnly,
                    onSelected: (v) => setState(() => _bookmarkedOnly = v),
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    label: Text(l10n.allUnits),
                    selected: _unitFilter == null,
                    onSelected: (_) => setState(() => _unitFilter = null),
                  ),
                ),
                ...units.map((u) => Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ChoiceChip(
                        label: Text(isAr ? u.titleAr : u.titleEn),
                        selected: _unitFilter == u.id,
                        onSelected: (_) => setState(() => _unitFilter = u.id),
                      ),
                    )),
              ],
            ),
          ),
          Expanded(
            child: termsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text(e.toString())),
              data: (terms) {
                final q = _search.text.trim().toLowerCase();
                final filtered = terms.where((t) {
                  if (_unitFilter != null && t.unitId != _unitFilter) return false;
                  if (_bookmarkedOnly && !bookmarkedIds.contains(t.id)) return false;
                  if (q.isEmpty) return true;
                  return t.termEn.toLowerCase().contains(q) ||
                      t.termAr.contains(q);
                }).toList();

                if (filtered.isEmpty) {
                  return EmptyStateView(
                    icon: Symbols.search_off_rounded,
                    message: l10n.noResults,
                  );
                }

                return ListView.builder(
                  itemCount: filtered.length,
                  itemExtent: 74,
                  itemBuilder: (context, idx) {
                    final t = filtered[idx];
                    final saved = bookmarkedIds.contains(t.id);
                    return ListTile(
                      title: Row(
                        children: [
                          Expanded(
                            child: LtrMedicalText(
                              t.termEn,
                              maxLines: 1,
                              style: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                          if (saved)
                            const Icon(Symbols.bookmark_rounded,
                                size: 18, color: AppColors.xpGold, fill: 1),
                        ],
                      ),
                      subtitle: Text(
                        t.termAr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: const Icon(Symbols.chevron_right_rounded),
                      onTap: () => context.push('/term/${t.id}'),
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
