import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/awrad/wird.dart';
import '../../l10n/gen/app_localizations.dart';
import 'alarm_providers.dart';

/// Warns when a call-style alarm is set but the phone will not let it fill
/// the screen, with a way to the setting. Checks again when the user comes
/// back from the phone's settings.
class FullScreenWarning extends ConsumerStatefulWidget {
  const FullScreenWarning({super.key, this.padding = const EdgeInsets.only(bottom: 12)});
  final EdgeInsets padding;

  @override
  ConsumerState<FullScreenWarning> createState() => _FullScreenWarningState();
}

class _FullScreenWarningState extends ConsumerState<FullScreenWarning> {
  bool _allowed = true;
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(onResume: _check);

  @override
  void initState() {
    super.initState();
    _lifecycle;
    _check();
  }

  Future<void> _check() async {
    final ok = await ref.read(alarmSchedulerProvider).canRingFullScreen();
    if (mounted && ok != _allowed) setState(() => _allowed = ok);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final anyCall = ref.watch(alarmAwradProvider)?.any((w) => !w.archived && w.alarm == AlarmStyle.call) ?? false;
    if (_allowed || !anyCall) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    return Padding(
      padding: widget.padding,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
        decoration: BoxDecoration(
          color: AppColors.rose.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.rose.withValues(alpha: 0.5)),
        ),
        child: Row(children: [
          Icon(Icons.phonelink_lock_rounded, color: AppColors.rose),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.fullScreenOff, style: AppText.body(14, w: FontWeight.w600)),
              Text(l.fullScreenOffBody, style: AppText.muted(12.5)),
            ]),
          ),
          TextButton(
            onPressed: () => ref.read(alarmSchedulerProvider).openFullScreenSettings(),
            child: Text(l.fullScreenAllow),
          ),
        ]),
      ),
    );
  }
}
