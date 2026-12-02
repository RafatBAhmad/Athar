import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/panel.dart';
import '../../domain/books/books.dart';
import '../../l10n/gen/app_localizations.dart';
import '../account/account_providers.dart';
import 'books_providers.dart';
import 'circles_providers.dart';
import 'circles_screen.dart';

/// The shelf: reading stats, benefits due for review, and the books.
class BooksScreen extends ConsumerWidget {
  const BooksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final books = ref.watch(booksProvider).value ?? const <Book>[];
    final stats = ref.watch(readingStatsProvider);
    final due = ref.watch(dueBenefitsProvider);
    final current = [for (final b in books) if (b.current) b];
    final finished = [for (final b in books) if (b.finished) b];
    final aside = [for (final b in books) if (b.archived && !b.finished) b];

    return Scaffold(
      appBar: AppBar(
        title: Text(l.tabBooks),
        actions: [
          if (ref.watch(remoteApiProvider) != null)
            IconButton(
              tooltip: l.circlesTitle,
              onPressed: () => context.push('/circles'),
              icon: const Icon(Icons.groups_rounded),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddBookSheet(context),
        icon: const Icon(Icons.add_rounded),
        label: Text(l.addBook),
      ),
      body: books.isEmpty
          ? _Empty()
          : ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 96), children: [
              _StatsCard(stats: stats),
              if (due.isNotEmpty) ...[
                const SizedBox(height: 12),
                _DueCard(count: due.length),
              ],
              if (current.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(l.readingNow, style: AppText.display(16)),
                const SizedBox(height: 8),
                for (final b in current) ...[
                  _BookCard(book: b, daysLeft: stats.daysToFinish(b)),
                  const SizedBox(height: 8),
                ],
              ],
              if (finished.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(l.finishedBooks(finished.length), style: AppText.display(16)),
                const SizedBox(height: 8),
                for (final b in finished) ...[
                  _BookCard(book: b),
                  const SizedBox(height: 8),
                ],
              ],
              if (aside.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(l.setAside, style: AppText.display(16, color: AppColors.muted)),
                const SizedBox(height: 8),
                for (final b in aside) ...[
                  _BookCard(book: b),
                  const SizedBox(height: 8),
                ],
              ],
            ]),
    );
  }
}

class _Empty extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.local_library_rounded, size: 44, color: AppColors.dawn.withValues(alpha: 0.8)),
          const SizedBox(height: 14),
          Text(l.emptyShelfTitle, style: AppText.display(20)),
          const SizedBox(height: 8),
          Text(l.emptyShelfBody, textAlign: TextAlign.center, style: AppText.muted(13.5)),
        ]),
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.stats});
  final ReadingStats stats;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final maxDay = stats.week.fold(1, (a, b) => b > a ? b : a);
    Widget figure(String value, String label) => Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value, style: AppText.display(22, color: AppColors.dawn)),
            Text(label, style: AppText.muted(11.5)),
          ]),
        );
    return Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          figure('${stats.weekPages}', l.pagesThisWeek),
          figure('${stats.daysReadThisWeek}/7', l.daysReadThisWeek),
          figure('${stats.monthPages}', l.pagesThisMonth),
        ]),
        const SizedBox(height: 12),
        // Pages per day, the last seven days; today at the end.
        SizedBox(
          height: 44,
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (final (i, p) in stats.week.indexed) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: Container(
                  height: p == 0 ? 4 : 6 + 38 * p / maxDay,
                  decoration: BoxDecoration(
                    color: p == 0 ? AppColors.panel2 : AppColors.dawn.withValues(alpha: i == 6 ? 1 : 0.6),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ]),
        ),
      ]),
    );
  }
}

class _DueCard extends StatelessWidget {
  const _DueCard({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Material(
      color: AppColors.sage.withValues(alpha: 0.10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: AppColors.sage.withValues(alpha: 0.5)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => context.push('/benefits'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Icon(Icons.style_rounded, color: AppColors.sage),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.benefitsDue(count), style: AppText.body(15, w: FontWeight.w500)),
                Text(l.benefitsDueHint, style: AppText.muted(12)),
              ]),
            ),
            Icon(Icons.chevron_left_rounded, color: AppColors.muted),
          ]),
        ),
      ),
    );
  }
}

class _BookCard extends StatelessWidget {
  const _BookCard({required this.book, this.daysLeft});
  final Book book;
  final int? daysLeft;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Material(
      color: AppColors.panel,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: AppColors.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => showBookSheet(context, book.id),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Container(
              width: 44,
              height: 60,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.dawn.withValues(alpha: book.current ? 0.16 : 0.06),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.dawn.withValues(alpha: 0.4)),
              ),
              child: Icon(
                book.finished ? Icons.check_rounded : Icons.menu_book_rounded,
                color: book.finished ? AppColors.sage : AppColors.dawn,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(book.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(15, w: FontWeight.w500)),
                if (book.author.isNotEmpty)
                  Text(book.author, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.muted(12)),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: book.progress,
                    minHeight: 6,
                    backgroundColor: AppColors.panel2,
                    color: book.finished ? AppColors.sage : AppColors.dawn,
                  ),
                ),
                const SizedBox(height: 6),
                Row(children: [
                  Expanded(child: Text(l.pagesOf(book.pagesRead, book.totalPages), style: AppText.muted(11.5))),
                  if (daysLeft != null) Text(l.finishIn(daysLeft!), style: AppText.muted(11.5)),
                ]),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

InputDecoration _field(String label) => InputDecoration(
      labelText: label,
      filled: true,
      fillColor: AppColors.panel2,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
    );

/// Title, author and page count of a new book.
Future<void> showAddBookSheet(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.panel,
      showDragHandle: true,
      builder: (_) => const _AddBookSheet(),
    );

class _AddBookSheet extends ConsumerStatefulWidget {
  const _AddBookSheet();

  @override
  ConsumerState<_AddBookSheet> createState() => _AddBookSheetState();
}

class _AddBookSheetState extends ConsumerState<_AddBookSheet> {
  final _title = TextEditingController();
  final _author = TextEditingController();
  final _pages = TextEditingController();

  @override
  void initState() {
    super.initState();
    for (final c in [_title, _pages]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _author.dispose();
    _pages.dispose();
    super.dispose();
  }

  int? get _pageCount {
    final n = int.tryParse(_pages.text.trim());
    return n != null && n > 0 ? n : null;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final valid = _title.text.trim().isNotEmpty && _pageCount != null;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(l.addBook, style: AppText.display(19)),
        const SizedBox(height: 14),
        TextField(controller: _title, decoration: _field(l.bookTitle), textInputAction: TextInputAction.next),
        const SizedBox(height: 10),
        TextField(controller: _author, decoration: _field(l.bookAuthor), textInputAction: TextInputAction.next),
        const SizedBox(height: 10),
        TextField(
          controller: _pages,
          decoration: _field(l.bookPages),
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: valid
              ? () async {
                  final navigator = Navigator.of(context);
                  await ref
                      .read(bookActionsProvider)
                      .add(title: _title.text, author: _author.text, totalPages: _pageCount!);
                  navigator.pop();
                }
              : null,
          child: Text(l.save),
        ),
      ]),
    );
  }
}

/// One book: log pages, record benefits, set it aside.
Future<void> showBookSheet(BuildContext context, String bookId) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.panel,
      showDragHandle: true,
      builder: (_) => _BookSheet(bookId: bookId),
    );

class _BookSheet extends ConsumerWidget {
  const _BookSheet({required this.bookId});
  final String bookId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final book = (ref.watch(booksProvider).value ?? const <Book>[]).where((b) => b.id == bookId).firstOrNull;
    if (book == null) return const SizedBox(height: 120);
    final benefits = [
      for (final b in ref.watch(benefitsProvider).value ?? const <Benefit>[])
        if (b.bookId == bookId) b
    ];
    final actions = ref.read(bookActionsProvider);
    final messenger = ScaffoldMessenger.of(context);

    Future<void> log(int pages) async {
      HapticFeedback.lightImpact();
      await actions.logReading(bookId, pages);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l.readingLogged(pages))));
    }

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Text(book.title, style: AppText.display(20)),
          if (book.author.isNotEmpty) Text(book.author, style: AppText.muted(13)),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: book.progress,
              minHeight: 8,
              backgroundColor: AppColors.panel2,
              color: book.finished ? AppColors.sage : AppColors.dawn,
            ),
          ),
          const SizedBox(height: 6),
          Text(l.pagesOf(book.pagesRead, book.totalPages), style: AppText.muted(12)),
          if (ref.watch(sessionProvider).value != null) ...[
            const SizedBox(height: 10),
            switch (ref.watch(circleLinksProvider).entries.where((e) => e.value == bookId).firstOrNull) {
              final link? => OutlinedButton.icon(
                  icon: const Icon(Icons.groups_rounded),
                  label: Text(l.openCircle),
                  onPressed: () => context.push('/circles/${link.key}'),
                ),
              null => OutlinedButton.icon(
                  icon: const Icon(Icons.group_add_rounded),
                  label: Text(l.createCircle),
                  onPressed: () => createCircleDialog(context, ref, book),
                ),
            },
          ],
          if (!book.finished) ...[
            const SizedBox(height: 16),
            Text(l.logPagesToday, style: AppText.body(14, w: FontWeight.w500)),
            const SizedBox(height: 8),
            Row(children: [
              for (final n in [5, 10, 20]) ...[
                Expanded(child: OutlinedButton(onPressed: () => log(n), child: Text('+$n', textDirection: TextDirection.ltr))),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    final n = await _askNumber(context, l.logPagesToday, max: book.remaining);
                    if (n != null) await log(n);
                  },
                  child: const Icon(Icons.more_horiz_rounded),
                ),
              ),
            ]),
          ],
          const SizedBox(height: 20),
          Row(children: [
            Expanded(child: Text(l.benefitsTitle, style: AppText.display(16))),
            TextButton.icon(
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(l.addBenefit),
              onPressed: () => showAddBenefitSheet(context, bookId),
            ),
          ]),
          if (benefits.isEmpty)
            Text(l.benefitsEmpty, style: AppText.muted(12.5))
          else
            for (final b in benefits)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.panel2,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  if (b.question != null) Text(b.question!, style: AppText.body(13, color: AppColors.sage)),
                  Text(b.text, style: AppText.body(14)),
                  if (b.page != null) Text(l.pageN(b.page!), style: AppText.muted(11.5)),
                ]),
              ),
          if (book.current) ...[
            const SizedBox(height: 16),
            TextButton.icon(
              icon: const Icon(Icons.inventory_2_outlined, size: 18),
              label: Text(l.setBookAside),
              onPressed: () async {
                Navigator.pop(context);
                await actions.archive(bookId);
              },
            ),
          ],
        ],
      ),
    );
  }
}

Future<int?> _askNumber(BuildContext context, String title, {required int max}) {
  final c = TextEditingController();
  return showDialog<int>(
    context: context,
    builder: (context) {
      final l = AppLocalizations.of(context);
      int? value() {
        final n = int.tryParse(c.text.trim());
        return n != null && n > 0 ? n.clamp(1, max) : null;
      }

      return AlertDialog(
        title: Text(title),
        content: TextField(
          controller: c,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: _field(l.pagesLabel),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, value()), child: Text(l.save)),
        ],
      );
    },
  ).whenComplete(c.dispose);
}

/// A benefit from a book, with an optional question to recall it by.
Future<void> showAddBenefitSheet(BuildContext context, String bookId) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.panel,
      showDragHandle: true,
      builder: (_) => _AddBenefitSheet(bookId: bookId),
    );

class _AddBenefitSheet extends ConsumerStatefulWidget {
  const _AddBenefitSheet({required this.bookId});
  final String bookId;

  @override
  ConsumerState<_AddBenefitSheet> createState() => _AddBenefitSheetState();
}

class _AddBenefitSheetState extends ConsumerState<_AddBenefitSheet> {
  final _text = TextEditingController();
  final _question = TextEditingController();
  final _page = TextEditingController();

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    _question.dispose();
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(l.addBenefit, style: AppText.display(19)),
        const SizedBox(height: 4),
        Text(l.addBenefitHint, style: AppText.muted(12.5)),
        const SizedBox(height: 14),
        TextField(controller: _text, minLines: 3, maxLines: 6, decoration: _field(l.benefitText)),
        const SizedBox(height: 10),
        TextField(controller: _question, decoration: _field(l.benefitQuestion)),
        const SizedBox(height: 10),
        TextField(
          controller: _page,
          decoration: _field(l.benefitPage),
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _text.text.trim().isEmpty
              ? null
              : () async {
                  final navigator = Navigator.of(context);
                  await ref.read(bookActionsProvider).addBenefit(
                        widget.bookId,
                        text: _text.text,
                        question: _question.text,
                        page: int.tryParse(_page.text.trim()),
                      );
                  navigator.pop();
                },
          child: Text(l.save),
        ),
      ]),
    );
  }
}
