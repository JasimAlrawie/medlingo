import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../core/database/app_database.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/ltr_medical_text.dart';

class WeakTermsScreen extends ConsumerWidget {
  const WeakTermsScreen({super.key});

  Future<List<Term>> _loadWeakTerms(AppDatabase db) async {
    final weak = await db.getWeakProgress();
    if (weak.isEmpty) return const [];
    return db.getTermsByIds(weak.map((e) => e.termId).toList());
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final db = ref.watch(appDatabaseProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.weakTerms)),
      body: FutureBuilder<List<Term>>(
        future: _loadWeakTerms(db),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final terms = snapshot.data!;
          if (terms.isEmpty) {
            return EmptyStateView(
              icon: Symbols.verified_rounded,
              message: l10n.noWeakTerms,
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: terms.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, idx) {
              final t = terms[idx];
              return Card(
                child: ListTile(
                  leading: const Icon(Symbols.warning_rounded,
                      color: AppColors.wrongCrimson),
                  title: LtrMedicalText(
                    t.termEn,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(t.termAr),
                  trailing: const Icon(Symbols.chevron_right_rounded),
                  onTap: () => context.push('/term/${t.id}'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
