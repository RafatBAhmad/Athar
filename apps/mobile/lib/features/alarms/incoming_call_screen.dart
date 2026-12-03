import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../data/alarms/alarm_service.dart';
import '../../domain/alarms/alarm_plan.dart';
import '../../domain/alarms/clock.dart';
import '../../domain/awrad/wird.dart';
import '../../l10n/gen/app_localizations.dart';
import '../today/today_screen.dart';
import 'alarm_providers.dart';

/// A ringing call looks the same in either theme: the night palette.
const _night = Palette.dark;

/// Shown when a call-style alarm opens the app: answer to go to the wird,
/// or put it off for ten minutes.
class IncomingCallScreen extends ConsumerStatefulWidget {
  const IncomingCallScreen({super.key, required this.wirdId});
  final String wirdId;

  @override
  ConsumerState<IncomingCallScreen> createState() => _IncomingCallScreenState();
}

class _IncomingCallScreenState extends ConsumerState<IncomingCallScreen> with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))..repeat();

  @override
  void initState() {
    super.initState();
    HapticFeedback.heavyImpact();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final wird = ref.watch(ringableProvider).where((w) => w.id == widget.wirdId).firstOrNull;
    final title = wird?.title ?? '';
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.55),
            radius: 1.1,
            colors: [const Color(0xFF2D3A6E), _night.night],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 48, 24, 40),
            child: Column(children: [
              Text(l.callKicker, style: AppText.body(13, color: _night.muted)),
              const SizedBox(height: 8),
              Text(title, textAlign: TextAlign.center, style: AppText.display(32, color: _night.text)),
              if (wird != null) ...[
                const SizedBox(height: 4),
                Text(isClockAlarm(wird.id) ? wird.detail : slotLabel(l, wird.anchor),
                    style: AppText.body(15, color: _night.dawn)),
              ],
              const Spacer(),
              SizedBox(
                width: 220,
                height: 220,
                child: AnimatedBuilder(
                  animation: _pulse,
                  builder: (_, _) => CustomPaint(
                    painter: _RipplePainter(reduceMotion ? 0.3 : _pulse.value),
                    child: Center(
                      child: Image.asset('assets/branding/splash.png', width: 150, height: 150),
                    ),
                  ),
                ),
              ),
              const Spacer(),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                _RoundButton(
                  color: const Color(0xFFE25B5B),
                  icon: Icons.call_end_rounded,
                  label: l.callLater,
                  onTap: () async {
                    await ref.read(alarmSchedulerProvider).dismissShown();
                    if (wird != null) {
                      await ref.read(alarmSchedulerProvider).snooze(AlarmPayload(
                            wirdId: wird.id,
                            title: wird.title,
                            body: l.alarmBody(wird.title),
                            style: AlarmStyle.call,
                          ));
                    }
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.callSnoozed)));
                    context.go('/today');
                  },
                ),
                _RoundButton(
                  color: const Color(0xFF3DBB7C),
                  icon: Icons.call_rounded,
                  label: l.callAnswer,
                  onTap: () {
                    ref.read(alarmSchedulerProvider).dismissShown();
                    context.go(isPrayerAlarm(widget.wirdId) || isClockAlarm(widget.wirdId)
                        ? '/today'
                        : '/wird/${widget.wirdId}');
                  },
                ),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.color, required this.icon, required this.label, required this.onTap});
  final Color color;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  // The circle and its label are one target, so a tap on either works.
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              DecoratedBox(
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: SizedBox(width: 72, height: 72, child: Icon(icon, color: Colors.white, size: 32)),
              ),
              const SizedBox(height: 8),
              Text(label, style: AppText.body(14, color: _night.text)),
            ]),
          ),
        ),
      );
}

class _RipplePainter extends CustomPainter {
  _RipplePainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    for (final phase in [0.0, 0.5]) {
      final p = (t + phase) % 1;
      canvas.drawCircle(
        c,
        size.width * (0.32 + 0.18 * p),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = _night.dawn.withValues(alpha: 0.5 * (1 - p)),
      );
    }
  }

  @override
  bool shouldRepaint(_RipplePainter old) => old.t != t;
}
