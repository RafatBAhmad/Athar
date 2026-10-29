import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/books/books.dart';
import '../../l10n/gen/app_localizations.dart';
import 'books_providers.dart';

/// Reviews the benefits that are due, one card at a time: recall first,
/// then reveal and say whether it was remembered.
class BenefitReviewScreen extends ConsumerStatefulWidget {
  const BenefitReviewScreen({super.key});

  @override
  ConsumerState<BenefitReviewScreen> createState() => _BenefitReviewScreenState();
}

class _BenefitReviewScreenState extends ConsumerState<BenefitReviewScreen> {
  bool _revealed = false;
  int _reviewed = 0;

  Future<void> _grade(Benefit b, bool remembered) async {
    HapticFeedback.lightImpact();
    await ref.read(bookActionsProvider).reviewBenefit(b.id, remembered: remembered);
    setState(() {
      _revealed = false;
      _reviewed++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final due = ref.watch(dueBenefitsProvider);
    final books = {for (final b in ref.watch(booksProvider).value ?? const <Book>[]) b.id: b};
    final card = due.firstOrNull;

    return Scaffold(
      appBar: AppBar(title: Text(l.reviewBenefits)),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: card == null
            ? Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.task_alt_rounded, size: 48, color: AppColors.sage),
                  const SizedBox(height: 12),
                  Text(l.benefitsAllDone, style: AppText.display(20)),
                  const SizedBox(height: 6),
                  Text(l.benefitsReviewedCount(_reviewed), style: AppText.muted(13)),
                  const SizedBox(height: 20),
                  FilledButton(onPressed: () => Navigator.pop(context), child: Text(l.close)),
                ]),
              )
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(l.benefitsLeft(due.length), style: AppText.muted(12.5)),
                const SizedBox(height: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _revealed = true),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: Container(
                        key: ValueKey('${card.id}-$_revealed'),
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: _revealed ? AppColors.panel2 : AppColors.panel,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: _revealed ? AppColors.sage : AppColors.line),
                        ),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                          Text(books[card.bookId]?.title ?? '', style: AppText.body(13, color: AppColors.dawn)),
                          if (card.page != null) Text(l.pageN(card.page!), style: AppText.muted(11.5)),
                          const Spacer(),
                          Text(
                            _revealed ? card.text : (card.question ?? l.benefitRecallPrompt),
                            textAlign: TextAlign.center,
                            style: AppText.body(_revealed ? 18 : 20, w: _revealed ? FontWeight.w400 : FontWeight.w500),
                          ),
                          const Spacer(),
                          if (!_revealed)
                            Text(l.tapToShowBenefit, textAlign: TextAlign.center, style: AppText.muted(12)),
                        ]),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (_revealed)
                  Row(children: [
                    Expanded(
                      child: OutlinedButton(onPressed: () => _grade(card, false), child: Text(l.forgotIt)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(onPressed: () => _grade(card, true), child: Text(l.rememberedIt)),
                    ),
                  ])
                else
                  FilledButton(onPressed: () => setState(() => _revealed = true), child: Text(l.showBenefit)),
              ]),
      ),
    );
  }
}
