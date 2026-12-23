import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../core/database/app_database.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/widgets/empty_state_view.dart';
import 'dictionary_providers.dart';

class CustomDecksScreen extends ConsumerWidget {
  const CustomDecksScreen({super.key});

  Future<void> _showCreateDialog(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.createDeck),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(hintText: l10n.deckName),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    if (name != null && name.isNotEmpty) {
      await ref.read(appDatabaseProvider).createCustomDeck(name);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final decksAsync = ref.watch(customDecksStreamProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.customDecks)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateDialog(context, ref),
        icon: const Icon(Symbols.add_rounded),
        label: Text(l10n.createDeck),
      ),
      body: decksAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (decks) {
          if (decks.isEmpty) {
            return EmptyStateView(
              icon: Symbols.folder_open_rounded,
              message: l10n.customDecks,
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: decks.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, idx) {
              final d = decks[idx];
              return Card(
                child: ListTile(
                  leading: const Icon(Symbols.folder_special_rounded),
                  title: Text(d.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                  trailing: IconButton(
                    icon: const Icon(Symbols.delete_outline_rounded),
                    onPressed: () =>
                        ref.read(appDatabaseProvider).deleteCustomDeck(d.id),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
