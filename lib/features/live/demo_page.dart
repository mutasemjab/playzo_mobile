import 'dart:async';

import '../../data/packaged_catalog.dart';
import '../../ui/kit.dart';
import '../play/game_surface.dart';
import 'live_page.dart';

/// A robot plays Originals on this phone, offline too. It is always labelled.
class DemoPage extends StatefulWidget {
  const DemoPage(this.slug, {super.key});
  final String slug;
  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> {
  late final order = Originals.labels.keys.toList()
    ..remove(widget.slug)
    ..shuffle()
    ..insert(0, widget.slug);
  int index = 0;
  bool ready = false;
  Timer? pause;

  void message(String text) {
    if (!text.contains('playzo:finish')) return;
    pause ??= Timer(const Duration(seconds: 3), () {
      setState(() {
        index++;
        ready = false;
        pause = null;
      });
    });
  }

  @override
  void dispose() {
    pause?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slug = order[index % order.length];
    return SurfacePage(
      originalName(context, slug),
      Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
            child: Row(
              children: [
                Pill(context.l.robot, icon: I.robot, accent: context.accent),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.l.demoHint,
                    style: TextStyle(color: context.muted, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: OriginalSurface(
              slug,
              key: ValueKey(index),
              loaded: () => setState(() => ready = true),
              message: message,
              init: ready ? '{"type":"playzo:init","demo":true}' : null,
            ),
          ),
        ],
      ),
    );
  }
}
