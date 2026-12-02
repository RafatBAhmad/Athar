import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/panel.dart';
import '../../data/remote/remote_api.dart';
import '../../domain/books/books.dart';
import '../../domain/books/circles.dart';
import '../../l10n/gen/app_localizations.dart';
import '../account/account_providers.dart';
import '../mushaf/strength_colors.dart';
import 'circles_providers.dart';

/// The user's reading circles, and joining one with a code. Opened from an
/// invitation link, it offers to join with [joinCode] at once.
class CirclesScreen extends ConsumerStatefulWidget {
  const CirclesScreen({super.key, this.joinCode});
  final String? joinCode;

  @override
  ConsumerState<CirclesScreen> createState() => _CirclesScreenState();
}

class _CirclesScreenState extends ConsumerState<CirclesScreen> {
  @override
  void initState() {
    super.initState();
    final code = widget.joinCode;
    if (code == null || !isCircleCode(code)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Wait for a saved sign-in to load before deciding.
      final session = await ref.read(sessionProvider.future);
      if (session != null && mounted) await joinCircleDialog(context, ref, code: normaliseCircleCode(code));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final signedIn = ref.watch(sessionProvider).value != null;
    final circles = ref.watch(circlesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.circlesTitle)),
      floatingActionButton: signedIn
          ? FloatingActionButton.extended(
              onPressed: () => joinCircleDialog(context, ref),
              icon: const Icon(Icons.group_add_rounded),
              label: Text(l.joinCircle),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: () => ref.read(circlesProvider.notifier).refresh(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          children: [
            Text(l.circlesHint, style: AppText.muted(13)),
            const SizedBox(height: 14),
            if (!signedIn)
              Panel(child: Text(l.circlesSignIn, style: AppText.body(14)))
            else
              ...switch (circles) {
                AsyncData(:final value) when value.isEmpty => [
                    Panel(child: Text(l.circlesEmpty, style: AppText.muted(13.5))),
                  ],
                AsyncData(:final value) => [
                    for (final c in value) ...[_CircleTile(circle: c), const SizedBox(height: 10)],
                  ],
                AsyncError() => [Panel(child: Text(l.circleError, style: AppText.muted(13.5)))],
                _ => [const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))],
              },
          ],
        ),
      ),
    );
  }
}

class _CircleTile extends StatelessWidget {
  const _CircleTile({required this.circle});
  final ReadingCircle circle;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final me = circle.me;
    return Material(
      color: AppColors.panel,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: AppColors.line)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/circles/${circle.id}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Expanded(child: Text(circle.name, style: AppText.display(16))),
              if (circle.isLeader) Icon(Icons.workspace_premium_rounded, size: 18, color: AppColors.dawn),
            ]),
            Text('${circle.bookTitle} · ${l.circleMembers(circle.members.length)}', style: AppText.muted(12.5)),
            if (me != null) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: circle.progressOf(me),
                  minHeight: 6,
                  backgroundColor: AppColors.panel2,
                  color: AppColors.dawn,
                ),
              ),
              const SizedBox(height: 4),
              Text(l.pagesOf(me.pagesRead, circle.totalPages), style: AppText.muted(11.5)),
            ],
          ]),
        ),
      ),
    );
  }
}

/// One circle: its code to share, and every member's progress.
class CircleScreen extends ConsumerWidget {
  const CircleScreen({super.key, required this.circleId});
  final int circleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = ref.watch(circlesProvider).value?.where((c) => c.id == circleId).firstOrNull;
    if (c == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
    }
    final now = ref.watch(clockProvider)();
    final link = '${ref.watch(remoteConfigProvider).apiUrl.replaceAll(RegExp(r'/$'), '')}/c/${c.code}';
    return Scaffold(
      appBar: AppBar(
        title: Text(c.name),
        actions: [
          PopupMenuButton<String>(
            onSelected: (_) => _leave(context, ref, c),
            itemBuilder: (_) => [PopupMenuItem(value: 'leave', child: Text(c.isLeader ? l.endCircle : l.leaveCircle))],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(circlesProvider.notifier).refresh(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            Text(c.bookTitle, style: AppText.display(18)),
            if (c.bookAuthor.isNotEmpty) Text(c.bookAuthor, style: AppText.muted(13)),
            const SizedBox(height: 12),
            Panel(
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(l.circleCode, style: AppText.muted(12)),
                    GestureDetector(
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: c.code));
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.circleCopied)));
                      },
                      child: Text(c.code,
                          textDirection: TextDirection.ltr,
                          style: AppText.display(28, w: FontWeight.w700, color: AppColors.dawn)
                              .copyWith(letterSpacing: 4)),
                    ),
                  ]),
                ),
                FilledButton.icon(
                  icon: const Icon(Icons.share_rounded),
                  label: Text(l.circleShare),
                  onPressed: () => SharePlus.instance
                      .share(ShareParams(text: l.circleInvite(c.bookTitle, c.code, link), subject: c.name)),
                ),
              ]),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: Text(l.circleMembers(c.members.length), style: AppText.display(16))),
              Text(l.circleAverage(c.averagePages), style: AppText.muted(12.5)),
            ]),
            const SizedBox(height: 8),
            for (final m in c.members)
              _MemberRow(
                circle: c,
                member: m,
                now: now,
                onRemove: c.isLeader && !m.isMe ? () => _remove(context, ref, c, m) : null,
              ),
            const SizedBox(height: 8),
            Text(l.circleAutoProgress, style: AppText.muted(12)),
          ],
        ),
      ),
    );
  }

  Future<void> _leave(BuildContext context, WidgetRef ref, ReadingCircle c) async {
    final l = AppLocalizations.of(context);
    final ok = await _confirm(context, c.isLeader ? l.endCircle : l.leaveCircle,
        c.isLeader ? l.endCircleConfirm : l.leaveCircleConfirm);
    if (!ok || !context.mounted) return;
    try {
      await ref.read(circleActionsProvider).leave(c);
      if (context.mounted) context.pop();
    } on Object {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.circleError)));
    }
  }

  Future<void> _remove(BuildContext context, WidgetRef ref, ReadingCircle c, CircleMember m) async {
    final l = AppLocalizations.of(context);
    if (!await _confirm(context, l.removeMember, l.removeMemberConfirm(m.name))) return;
    try {
      await ref.read(circleActionsProvider).remove(c, m);
    } on Object {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.circleError)));
    }
  }
}

Future<bool> _confirm(BuildContext context, String title, String body) async {
  final l = AppLocalizations.of(context);
  return await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: AppColors.panel,
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(title)),
          ],
        ),
      ) ??
      false;
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({required this.circle, required this.member, required this.now, this.onRemove});
  final ReadingCircle circle;
  final CircleMember member;
  final DateTime now;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final m = member;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
      decoration: BoxDecoration(
        color: m.isMe ? AppColors.dawn.withValues(alpha: 0.10) : AppColors.panel,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: m.isMe ? AppColors.dawn.withValues(alpha: 0.5) : AppColors.line),
      ),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(child: Text(m.isMe ? '${m.name} (${l.circleYou})' : m.name, style: AppText.body(14, w: FontWeight.w600))),
              if (m.isLeader) ...[
                const SizedBox(width: 6),
                Tooltip(
                  message: l.circleLeader,
                  child: Icon(Icons.workspace_premium_rounded, size: 16, color: AppColors.dawn),
                ),
              ],
            ]),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: circle.progressOf(m),
                minHeight: 6,
                backgroundColor: AppColors.panel2,
                color: m.pagesRead >= circle.totalPages ? AppColors.sage : AppColors.dawn,
              ),
            ),
            const SizedBox(height: 4),
            Text('${l.pagesOf(m.pagesRead, circle.totalPages)} · ${agoDays(l, m.updatedAt.toLocal(), now)}',
                style: AppText.muted(11.5)),
          ]),
        ),
        if (onRemove != null)
          IconButton(tooltip: l.removeMember, onPressed: onRemove, icon: const Icon(Icons.person_remove_outlined)),
      ]),
    );
  }
}

/// Asks for a code and the name to show, then joins and opens the circle.
Future<void> joinCircleDialog(BuildContext context, WidgetRef ref, {String code = ''}) async {
  final l = AppLocalizations.of(context);
  final result = await _askCircleDetails(context,
      title: l.joinCircle,
      first: (label: l.circleCode, initial: code, ltr: true),
      name: ref.read(circleDisplayNameProvider),
      action: l.join,
      valid: (code, name) => isCircleCode(code) && name.trim().isNotEmpty);
  if (result == null || !context.mounted) return;
  try {
    final c = await ref.read(circleActionsProvider).join(result.$1, displayName: result.$2.trim());
    if (context.mounted) context.push('/circles/${c.id}');
  } on RemoteException catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.status == 404 ? l.circleNotFound : l.circleError)));
    }
  } on Object {
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.circleError)));
  }
}

/// Asks for a circle name and the name to show, then creates the circle for
/// [book] and opens it.
Future<void> createCircleDialog(BuildContext context, WidgetRef ref, Book book) async {
  final l = AppLocalizations.of(context);
  final result = await _askCircleDetails(context,
      title: l.createCircle,
      first: (label: l.circleName, initial: l.circleDefaultName(book.title), ltr: false),
      name: ref.read(circleDisplayNameProvider),
      action: l.create,
      valid: (n, name) => n.trim().isNotEmpty && name.trim().isNotEmpty);
  if (result == null || !context.mounted) return;
  try {
    final c = await ref.read(circleActionsProvider).create(book, name: result.$1.trim(), displayName: result.$2.trim());
    if (context.mounted) context.push('/circles/${c.id}');
  } on Object {
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.circleError)));
  }
}

Future<(String, String)?> _askCircleDetails(
  BuildContext context, {
  required String title,
  required ({String label, String initial, bool ltr}) first,
  required String name,
  required String action,
  required bool Function(String, String) valid,
}) {
  final l = AppLocalizations.of(context);
  final a = TextEditingController(text: first.initial);
  final b = TextEditingController(text: name);
  return showDialog<(String, String)>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        backgroundColor: AppColors.panel,
        title: Text(title),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
            controller: a,
            autofocus: true,
            textDirection: first.ltr ? TextDirection.ltr : null,
            textCapitalization: first.ltr ? TextCapitalization.characters : TextCapitalization.sentences,
            decoration: InputDecoration(labelText: first.label),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: b,
            decoration: InputDecoration(labelText: l.yourNameInCircle, helperText: l.yourNameInCircleHint),
            onChanged: (_) => setState(() {}),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
          FilledButton(
            onPressed: valid(a.text, b.text) ? () => Navigator.pop(context, (a.text, b.text)) : null,
            child: Text(action),
          ),
        ],
      ),
    ),
  );
}
