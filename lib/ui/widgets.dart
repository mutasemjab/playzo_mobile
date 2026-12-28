import 'kit.dart';

class Brand extends StatelessWidget {
  const Brand({super.key, this.size = 30});
  final double size;
  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        textDirection: TextDirection.ltr,
        children: [
          Image.asset(
            'assets/art/mark.png',
            height: size * 1.2,
            width: size * 1.2,
          ),
          const SizedBox(width: 5),
          Text(
            'Playzo',
            textDirection: TextDirection.ltr,
            style: TextStyle(
              fontFamily: 'Outfit',
              fontSize: size,
              fontWeight: FontWeight.w900,
              height: 1.08,
              letterSpacing: -1.6,
              color: context.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class Entrance extends StatelessWidget {
  const Entrance({super.key, required this.child, this.delay = 0});
  final Widget child;
  final int delay;
  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 380 + delay),
      builder: (context, t, child) {
        final progress = Interval(
          delay / (380 + delay),
          1,
          curve: Curves.easeOutCubic,
        ).transform(t);
        return Transform.translate(
          offset: Offset(0, (1 - progress) * 16),
          child: Opacity(opacity: progress, child: child),
        );
      },
      child: child,
    );
  }
}

class TapScale extends StatefulWidget {
  const TapScale({
    super.key,
    required this.onTap,
    required this.child,
    this.label,
  });
  final VoidCallback onTap;
  final Widget child;
  final String? label;
  @override
  State<TapScale> createState() => _TapScaleState();
}

class _TapScaleState extends State<TapScale> {
  bool _down = false;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: widget.label,
    child: MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        child: AnimatedScale(
          scale: _down ? .95 : 1,
          duration: const Duration(milliseconds: 130),
          curve: Curves.easeOut,
          child: widget.child,
        ),
      ),
    ),
  );
}

class RoundButton extends StatelessWidget {
  const RoundButton(
    this.icon,
    this.label,
    this.onTap, {
    super.key,
    this.color,
    this.glass = false,
    this.size = 46,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;
  final bool glass;
  final double size;
  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    child: TapScale(
      label: label,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        height: size,
        width: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: glass ? const Color(0x99141226) : context.card,
          border: Border.all(color: glass ? Colors.white24 : context.line),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          transitionBuilder: (c, animation) => ScaleTransition(
            scale: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutBack,
            ),
            child: c,
          ),
          child: Icon(
            icon,
            key: ValueKey(icon),
            size: size * .47,
            color: color ?? (glass ? Colors.white : context.ink),
          ),
        ),
      ),
    ),
  );
}

class ActionButton extends StatelessWidget {
  const ActionButton(
    this.title,
    this.onTap, {
    super.key,
    this.icon,
    this.busy = false,
    this.lime = false,
  });
  final String title;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool busy, lime;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: FilledButton(
      style: lime
          ? FilledButton.styleFrom(
              backgroundColor: Palette.lime,
              foregroundColor: Palette.ink,
              minimumSize: const Size(48, 58),
              shape: const StadiumBorder(),
            )
          : null,
      onPressed: busy ? null : onTap,
      child: busy
          ? const SizedBox.square(
              dimension: 21,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 23),
                  const SizedBox(width: 9),
                ],
                Flexible(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: lime ? 18 : 16,
                    ),
                  ),
                ),
              ],
            ),
    ),
  );
}

class Pill extends StatelessWidget {
  const Pill(
    this.title, {
    this.icon,
    this.accent,
    this.filled = false,
    this.onTap,
    super.key,
  });
  final String title;
  final IconData? icon;
  final Color? accent;
  final bool filled;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final ink = filled ? context.colors.onPrimary : accent ?? context.muted;
    final box = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: filled ? context.accent : context.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: filled ? context.accent : context.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: ink, size: 17),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: ink,
                fontSize: context.ar ? 12 : 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
    return onTap == null
        ? box
        : Semantics(
            selected: filled,
            child: TapScale(onTap: onTap!, child: box),
          );
  }
}

class Panel extends StatelessWidget {
  const Panel({required this.child, this.padding = 16, this.tint, super.key});
  final Widget child;
  final double padding;
  final Color? tint;
  @override
  Widget build(BuildContext context) => Material(
    color: tint ?? context.card,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      side: BorderSide(color: context.line),
      borderRadius: BorderRadius.circular(24),
    ),
    child: SizedBox(
      width: double.infinity,
      child: Padding(padding: EdgeInsets.all(padding), child: child),
    ),
  );
}

class Zero extends StatelessWidget {
  const Zero(
    this.message, {
    super.key,
    this.retry,
    this.icon = P.gameController,
    this.hint,
  });
  final String message;
  final String? hint;
  final IconData icon;
  final VoidCallback? retry;
  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 78,
            height: 78,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.accent.withValues(alpha: .12),
            ),
            child: Icon(icon, color: context.accent, size: 35),
          ),
          const SizedBox(height: 18),
          Text(
            message,
            textAlign: TextAlign.center,
            style: context.heading(18),
          ),
          if (hint != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                hint!,
                textAlign: TextAlign.center,
                style: TextStyle(color: context.muted),
              ),
            ),
          if (retry != null)
            Padding(
              padding: const EdgeInsets.only(top: 15),
              child: FilledButton.tonalIcon(
                icon: const Icon(P.arrowClockwise),
                label: Text(context.l.retry),
                onPressed: retry,
              ),
            ),
        ],
      ),
    ),
  );
}

class AsyncBody<T> extends StatelessWidget {
  const AsyncBody(this.cubit, this.retry, this.builder, {super.key});
  final LoadCubit<T> cubit;
  final VoidCallback retry;
  final Widget Function(T) builder;
  @override
  Widget build(BuildContext context) =>
      BlocBuilder<LoadCubit<T>, AsyncState<T>>(
        bloc: cubit,
        builder: (context, state) {
          if (state.value != null) return builder(state.value as T);
          if (state.problem != null) {
            return Zero(
              context.explain(state.problem),
              icon: P.wifiSlash,
              retry: retry,
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      );
}

class Stats extends StatelessWidget {
  const Stats(this.values, {super.key});
  final List<(IconData, String, String)> values;
  @override
  Widget build(BuildContext context) => Panel(
    padding: 15,
    child: Row(
      children: [
        for (final value in values)
          Expanded(
            child: Column(
              children: [
                Icon(value.$1, size: 22, color: context.accent),
                const SizedBox(height: 5),
                FittedBox(child: Text(value.$2, style: context.heading(21))),
                const SizedBox(height: 3),
                Text(
                  value.$3,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.muted, fontSize: 12),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.label, {super.key, this.trailing});
  final String label;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 12),
    child: Row(
      children: [
        Expanded(child: Text(label, style: context.heading(19))),
        ?trailing,
      ],
    ),
  );
}

class SurfacePage extends StatelessWidget {
  const SurfacePage(this.title, this.child, {super.key, this.actions});
  final String title;
  final Widget child;
  final List<Widget>? actions;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title), actions: actions),
    body: SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: child,
        ),
      ),
    ),
  );
}
