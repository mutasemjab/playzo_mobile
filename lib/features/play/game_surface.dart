import '../../data/packaged_catalog.dart';
import '../../ui/kit.dart';
import '../settings/settings_cubit.dart';
import 'surface_mobile.dart' if (dart.library.js_interop) 'surface_web.dart';

export 'surface_mobile.dart' if (dart.library.js_interop) 'surface_web.dart';

/// Shows a packaged Original in the player's language.
class OriginalSurface extends StatefulWidget {
  const OriginalSurface(
    this.slug, {
    required this.loaded,
    required this.message,
    this.failed,
    this.init,
    this.feed,
    super.key,
  });
  final String slug;
  final VoidCallback loaded;
  final ValueChanged<String> message;
  final ValueChanged<Problem>? failed;
  final String? init;
  final Stream<String>? feed;
  @override
  State<OriginalSurface> createState() => _OriginalSurfaceState();
}

class _OriginalSurfaceState extends State<OriginalSurface> {
  String? markup;
  @override
  void initState() {
    super.initState();
    Originals.document(
      widget.slug,
      context.read<SettingsCubit>().state.lang,
    ).then(
      (value) {
        if (mounted) setState(() => markup = value);
      },
      onError: (Object _) {
        if (mounted) widget.failed?.call(Problem.unsupported);
      },
    );
  }

  @override
  Widget build(BuildContext context) => markup == null
      ? const ColoredBox(color: Color(0xff0d0e14))
      : GameSurface(
          markup: markup,
          loaded: widget.loaded,
          message: widget.message,
          failed: widget.failed,
          init: widget.init,
          feed: widget.feed,
        );
}
