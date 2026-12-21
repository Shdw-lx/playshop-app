import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/favorites/data/collections_controller.dart';

/// Demande le nom d'une nouvelle collection. Renvoie null si annulé.
Future<String?> askCollectionName(BuildContext context) =>
    showDialog<String>(context: context, builder: (_) => const _NameDialog());

class _NameDialog extends StatefulWidget {
  const _NameDialog();

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    final v = _text.text.trim();
    if (v.isNotEmpty) Navigator.of(context).pop(v);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      backgroundColor: PsColors.indigoInk,
      title: Text(
        l10n.favoritesNewCollection,
        style: const TextStyle(color: Colors.white),
      ),
      content: TextField(
        controller: _text,
        autofocus: true,
        maxLength: 40,
        textCapitalization: TextCapitalization.sentences,
        onSubmitted: (_) => _submit(),
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: l10n.collectionsNameHint,
          hintStyle: const TextStyle(color: PsBrand.fieldHint),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.collectionsCancel),
        ),
        TextButton(onPressed: _submit, child: Text(l10n.collectionsCreate)),
      ],
    );
  }
}

/// Feuille : ranger un favori dans une ou plusieurs collections.
Future<void> showCollectionPicker(BuildContext context, String itemKey) =>
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF121030),
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _PickerSheet(itemKey: itemKey),
    );

class _PickerSheet extends ConsumerWidget {
  const _PickerSheet({required this.itemKey});

  final String itemKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final collections = ref.watch(collectionsProvider);
    final notifier = ref.read(collectionsProvider.notifier);

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                l10n.collectionsAddTo,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            for (final c in collections)
              CheckboxListTile(
                value: c.keys.contains(itemKey),
                onChanged: (_) => notifier.toggleIn(c.id, itemKey),
                title: Text(
                  c.name,
                  style: const TextStyle(color: Colors.white),
                ),
                activeColor: PsColors.violetDeep,
                controlAffinity: ListTileControlAffinity.leading,
              ),
            ListTile(
              leading: const Icon(
                Icons.add_rounded,
                color: PsColors.violetSoft,
              ),
              title: Text(
                l10n.favoritesNewCollection,
                style: const TextStyle(color: PsColors.violetSoft),
              ),
              onTap: () async {
                final name = await askCollectionName(context);
                if (name == null) return;
                final id = await notifier.create(name);
                if (id != null) await notifier.toggleIn(id, itemKey);
              },
            ),
          ],
        ),
      ),
    );
  }
}
