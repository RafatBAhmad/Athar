import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/adhkar/adhkar.dart';
import '../../l10n/gen/app_localizations.dart';
import '../account/account_providers.dart';

/// Every collection of adhkar, readable at any time, and the user's
/// favourites. Reading here records the session but completes no wird.
class AdhkarLibraryScreen extends ConsumerWidget {
  const AdhkarLibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final content = ref.watch(adhkarProvider).value ?? AdhkarContent.empty;
    final favorites = content.byIds(ref.watch(favoriteAdhkarProvider));
    final collections = [
      for (final c in content.collections)
        if (content.itemsOf(c.id).isNotEmpty) c,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l.adhkarLibrary)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _CollectionTile(
            icon: Icons.star_rounded,
            title: l.favorites,
            subtitle: favorites.isEmpty ? l.favoritesEmpty : l.adhkarCount(favorites.length),
            onTap: favorites.isEmpty ? null : () => context.push('/adhkar/$favoritesCollection'),
          ),
          const SizedBox(height: 10),
          if (collections.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(l.adhkarLibraryEmpty, textAlign: TextAlign.center, style: AppText.muted(14)),
            ),
          for (final c in collections) ...[
            _CollectionTile(
              icon: collectionIcon(c.id),
              title: c.title,
              subtitle: l.adhkarCount(content.itemsOf(c.id).length),
              onTap: () => context.push('/adhkar/${c.id}'),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

/// An icon for each known collection; new ones get a general one.
IconData collectionIcon(String id) => switch (id) {
      'sabah' => Icons.wb_sunny_outlined,
      'masa' => Icons.nights_stay_outlined,
      'prayer' => Icons.mosque_outlined,
      'sleep' => Icons.bedtime_outlined,
      'wake' => Icons.wb_twilight_rounded,
      _ => Icons.auto_stories_outlined,
    };

class _CollectionTile extends StatelessWidget {
  const _CollectionTile({required this.icon, required this.title, required this.subtitle, this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.panel,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: AppColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.dawn.withValues(alpha: 0.14)),
              child: Icon(icon, color: AppColors.dawn),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: AppText.display(16)),
                const SizedBox(height: 2),
                Text(subtitle, style: AppText.muted(12.5)),
              ]),
            ),
            if (onTap != null) Icon(Icons.chevron_left_rounded, color: AppColors.muted),
          ]),
        ),
      ),
    );
  }
}
