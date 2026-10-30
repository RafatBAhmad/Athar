import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../core/theme/app_theme.dart';
import '../../data/remote/remote_api.dart';
import '../../domain/adhkar/adhkar.dart';
import '../../l10n/gen/app_localizations.dart';
import '../account/account_providers.dart';

/// Runs an admin edit and reports how it went.
Future<bool> _saveWith(BuildContext context, Future<void> Function() edit) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  try {
    await edit();
    messenger.showSnackBar(SnackBar(content: Text(l.adminSaved)));
    return true;
  } on RemoteException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(e.status == 403 ? l.adminForbidden : l.adminFailed(e.message))));
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(l.adminOffline)));
  }
  return false;
}

/// Shown only to admins: every collection, with how many adhkar it holds.
class AdminAdhkarScreen extends ConsumerWidget {
  const AdminAdhkarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    if (!ref.watch(isAdminProvider)) return Scaffold(appBar: AppBar(), body: Center(child: Text(l.adminForbidden)));
    final content = ref.watch(adhkarProvider).value ?? AdhkarContent.empty;
    return Scaffold(
      appBar: AppBar(title: Text(l.adminAdhkar)),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.create_new_folder_outlined),
        label: Text(l.adminNewCollection),
        onPressed: () => _editCollection(context, ref, null, content.collections.length + 1),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(adhkarProvider.notifier).refresh(force: true),
        child: ListView(padding: const EdgeInsets.only(bottom: 96), children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(l.adminAdhkarHint, style: AppText.muted(12.5)),
          ),
          for (final c in content.collections)
            ListTile(
              title: Text(c.title, style: AppText.body(15.5)),
              subtitle: Text(l.adhkarCount(content.itemsOf(c.id).length), style: AppText.muted(12)),
              trailing: IconButton(
                tooltip: l.adminRename,
                icon: const Icon(Icons.edit_outlined, size: 20),
                onPressed: () => _editCollection(context, ref, c, c.sort),
              ),
              onTap: () => context.push('/admin/adhkar/${c.id}'),
            ),
        ]),
      ),
    );
  }

  Future<void> _editCollection(BuildContext context, WidgetRef ref, AdhkarCollection? c, int sort) async {
    final l = AppLocalizations.of(context);
    final title = TextEditingController(text: c?.title ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(c == null ? l.adminNewCollection : l.adminRename),
        content: TextField(controller: title, autofocus: true, decoration: InputDecoration(labelText: l.adminCollectionTitle)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(l.save)),
        ],
      ),
    );
    final text = title.text.trim();
    title.dispose();
    if (ok != true || text.isEmpty || !context.mounted) return;
    final id = c?.id ?? 'c-${const Uuid().v4().substring(0, 8)}';
    await _saveWith(context,
        () => ref.read(adminActionsProvider).putCollection(AdhkarCollection(id: id, title: text, sort: sort)));
  }
}

/// One collection's adhkar, in reading order. Drag to reorder.
class AdminCollectionScreen extends ConsumerWidget {
  const AdminCollectionScreen({super.key, required this.collection});
  final String collection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    if (!ref.watch(isAdminProvider)) return Scaffold(appBar: AppBar(), body: Center(child: Text(l.adminForbidden)));
    final content = ref.watch(adhkarProvider).value ?? AdhkarContent.empty;
    final items = content.itemsOf(collection);
    return Scaffold(
      appBar: AppBar(title: Text(content.collection(collection)?.title ?? '')),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add_rounded),
        label: Text(l.adminAddDhikr),
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => DhikrEditorScreen(collection: collection, sort: items.length),
        )),
      ),
      body: items.isEmpty
          ? Center(child: Text(l.adminNoAdhkar, style: AppText.muted(13.5)))
          : ReorderableListView.builder(
              padding: const EdgeInsets.only(bottom: 96),
              itemCount: items.length,
              onReorderItem: (from, to) {
                final ids = [for (final d in items) d.id];
                ids.insert(to, ids.removeAt(from));
                _saveWith(context, () => ref.read(adminActionsProvider).reorder(collection, ids));
              },
              itemBuilder: (_, i) {
                final d = items[i];
                return ListTile(
                  key: ValueKey(d.id),
                  title: Text(d.text, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.body(14.5)),
                  subtitle: Text('×${d.repeat} · ${d.source}',
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.muted(12)),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => DhikrEditorScreen(collection: collection, sort: d.sort, existing: d),
                  )),
                );
              },
            ),
    );
  }
}

/// Adds or edits one dhikr. The text and its source are both required.
class DhikrEditorScreen extends ConsumerStatefulWidget {
  const DhikrEditorScreen({super.key, required this.collection, required this.sort, this.existing});
  final String collection;
  final int sort;
  final Dhikr? existing;

  @override
  ConsumerState<DhikrEditorScreen> createState() => _DhikrEditorScreenState();
}

class _DhikrEditorScreenState extends ConsumerState<DhikrEditorScreen> {
  late final _text = TextEditingController(text: widget.existing?.text);
  late final _source = TextEditingController(text: widget.existing?.source);
  late final _note = TextEditingController(text: widget.existing?.note);
  late final _repeat = TextEditingController(text: '${widget.existing?.repeat ?? 1}');
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    for (final c in [_text, _source, _repeat]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in [_text, _source, _note, _repeat]) {
      c.dispose();
    }
    super.dispose();
  }

  int? get _count {
    final n = int.tryParse(_repeat.text.trim());
    return n != null && n >= 1 && n <= 1000 ? n : null;
  }

  bool get _valid => _text.text.trim().isNotEmpty && _source.text.trim().isNotEmpty && _count != null;

  Future<void> _save() async {
    setState(() => _busy = true);
    final d = Dhikr(
      id: widget.existing?.id ?? const Uuid().v7(),
      collection: widget.collection,
      text: _text.text.trim(),
      source: _source.text.trim(),
      note: _note.text.trim(),
      repeat: _count!,
      sort: widget.sort,
    );
    final ok = await _saveWith(context, () => ref.read(adminActionsProvider).putDhikr(d));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final l = AppLocalizations.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(l.adminDeleteConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(l.deleteNote)),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    final ok = await _saveWith(context, () => ref.read(adminActionsProvider).deleteDhikr(widget.existing!.id));
    if (ok && mounted) Navigator.pop(context);
  }

  InputDecoration _field(String label, {String? hint}) => InputDecoration(
        labelText: label,
        hintText: hint,
        alignLabelWithHint: true,
        filled: true,
        fillColor: AppColors.panel2,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? l.adminAddDhikr : l.adminEditDhikr),
        actions: [
          if (widget.existing != null)
            IconButton(tooltip: l.deleteNote, icon: const Icon(Icons.delete_outline_rounded), onPressed: _busy ? null : _delete),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: FilledButton(onPressed: _busy || !_valid ? null : _save, child: Text(l.save)),
          ),
        ],
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), children: [
        TextField(controller: _text, minLines: 4, maxLines: 14, decoration: _field(l.adminDhikrText)),
        const SizedBox(height: 12),
        TextField(
          controller: _repeat,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: _field(l.adminDhikrRepeat),
        ),
        const SizedBox(height: 12),
        TextField(controller: _source, minLines: 1, maxLines: 3, decoration: _field(l.adminDhikrSource, hint: l.adminDhikrSourceHint)),
        const SizedBox(height: 12),
        TextField(controller: _note, minLines: 2, maxLines: 6, decoration: _field(l.adminDhikrNote)),
      ]),
    );
  }
}
