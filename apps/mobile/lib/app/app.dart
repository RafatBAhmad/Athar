import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import '../data/repositories/settings_repository.dart';
import '../l10n/gen/app_localizations.dart';
import 'providers.dart';
import 'router.dart';

class AtharApp extends ConsumerWidget {
  const AtharApp({super.key, this.locale = const Locale('ar')});
  final Locale locale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final choice = ref.watch(readingSettingsProvider.select((r) => r.theme));
    final brightness = switch (choice) {
      ThemeChoice.system => MediaQuery.platformBrightnessOf(context),
      ThemeChoice.light => Brightness.light,
      ThemeChoice.dark => Brightness.dark,
    };
    final palette = brightness == Brightness.dark ? Palette.dark : Palette.light;
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(palette),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => _PaletteScope(palette: palette, child: child!),
    );
  }
}

/// Screens read [AppColors] directly, so when the palette changes every
/// widget below is rebuilt in place, keeping navigation and state.
class _PaletteScope extends StatefulWidget {
  const _PaletteScope({required this.palette, required this.child});
  final Palette palette;
  final Widget child;

  @override
  State<_PaletteScope> createState() => _PaletteScopeState();
}

class _PaletteScopeState extends State<_PaletteScope> {
  @override
  void didUpdateWidget(_PaletteScope old) {
    super.didUpdateWidget(old);
    if (old.palette == widget.palette) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      void rebuild(Element e) {
        e.markNeedsBuild();
        e.visitChildren(rebuild);
      }

      (context as Element).visitChildren(rebuild);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
