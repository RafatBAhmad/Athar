import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../data/alarms/alarm_service.dart';
import '../../domain/awrad/wird.dart';
import '../../l10n/gen/app_localizations.dart';
import 'alarm_providers.dart';

IconData alarmIcon(AlarmStyle s) => switch (s) {
      AlarmStyle.none => Icons.notifications_off_outlined,
      AlarmStyle.notification => Icons.notifications_active_outlined,
      AlarmStyle.call => Icons.phone_in_talk_rounded,
    };

/// Choose how a wird reminds you, and try it.
Future<void> showAlarmSheet(BuildContext context, Wird wird) => showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.panel,
      showDragHandle: true,
      builder: (_) => _AlarmSheet(wird: wird),
    );

class _AlarmSheet extends ConsumerStatefulWidget {
  const _AlarmSheet({required this.wird});
  final Wird wird;

  @override
  ConsumerState<_AlarmSheet> createState() => _AlarmSheetState();
}

class _AlarmSheetState extends ConsumerState<_AlarmSheet> {
  late AlarmStyle _style = widget.wird.alarm;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);

    Future<void> choose(AlarmStyle s) async {
      final ok = await setWirdAlarm(ref, widget.wird, s);
      if (!ok) {
        messenger.showSnackBar(SnackBar(content: Text(l.alarmDenied)));
        return;
      }
      setState(() => _style = s);
    }

    Widget option(AlarmStyle s, String title, String? hint) => RadioListTile<AlarmStyle>(
          value: s,
          title: Row(children: [
            Icon(alarmIcon(s), size: 20, color: s == AlarmStyle.call ? AppColors.sage : AppColors.muted),
            const SizedBox(width: 10),
            Text(title),
          ]),
          subtitle: hint == null ? null : Text(hint, style: AppText.muted(12.5)),
        );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text('${l.alarmTitle} · ${widget.wird.title}', style: AppText.display(18)),
          ),
          const SizedBox(height: 6),
          RadioGroup<AlarmStyle>(
            groupValue: _style,
            onChanged: (s) => s == null ? null : choose(s),
            child: Column(children: [
              option(AlarmStyle.none, l.alarmNone, null),
              option(AlarmStyle.notification, l.alarmNotification, l.alarmNotificationHint),
              option(AlarmStyle.call, l.alarmCall, l.alarmCallHint),
            ]),
          ),
          if (_style != AlarmStyle.none)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: OutlinedButton.icon(
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(l.alarmPreview),
                onPressed: () async {
                  await ref.read(alarmSchedulerProvider).preview(AlarmPayload(
                        wirdId: widget.wird.id,
                        title: widget.wird.title,
                        body: l.alarmBody(widget.wird.title),
                        style: _style,
                      ));
                  messenger.showSnackBar(SnackBar(content: Text(l.alarmPreviewSent)));
                },
              ),
            ),
        ]),
      ),
    );
  }
}
