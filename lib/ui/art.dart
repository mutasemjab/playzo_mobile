import 'dart:math' as math;

import 'package:flutter_svg/flutter_svg.dart';

import '../core/environment.dart';
import '../data/packaged_catalog.dart';
import '../domain/game_names.dart';
import 'kit.dart';

extension GameArtwork on Game {
  String? get bundled {
    for (final slug in ['rush', 'prism', 'orbit']) {
      if (url.path.endsWith('/demo/$slug') &&
          cover?.path.endsWith('/assets/playzo/$slug.svg') == true) {
        return 'assets/art/$slug.png';
      }
    }
    return null;
  }

  String label(BuildContext context) => context.ar
      ? Originals.labels[original] ?? name
      : GameNames.games[context.lang]?[original]?.name ?? name;

  String? get localCover {
    if (cover != null && !cover!.path.contains('/assets/playzo/cards/')) {
      return null;
    }
    final key = original ?? (mentogames ? url.pathSegments.last : null);
    return key != null && RegExp(r'^[a-z0-9-]+$').hasMatch(key)
        ? 'assets/cards/$key.svg'
        : null;
  }

  String subtitle(BuildContext context) {
    if (mentogames) return context.l.mentoDescription;
    if (GameNames.games[context.lang]?[original] case final text?) {
      return text.hint;
    }
    if (context.ar) return description;
    return switch (bundled) {
      'assets/art/orbit.png' => context.l.orbitHint,
      'assets/art/rush.png' => context.l.rushHint,
      'assets/art/prism.png' => context.l.prismHint,
      _ => description,
    };
  }
}

class Cover extends StatelessWidget {
  const Cover(
    this.game, {
    this.radius = 0,
    this.alignment = Alignment.center,
    super.key,
  });
  final Game game;
  final double radius;
  final Alignment alignment;
  static void warm(BuildContext context, Game game) {
    if (game.bundled case final String path) {
      precacheImage(AssetImage(path), context);
    } else if (game.cover case final Uri uri) {
      if (context.read<Environment>().permits(uri) &&
          !uri.path.endsWith('.svg')) {
        precacheImage(
          NetworkImage(uri.toString()),
          context,
          onError: (_, _) {},
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final uri = game.cover;
    Widget fallback() => DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.primaries[game.id % Colors.primaries.length],
            const Color(0xff281669),
          ],
        ),
      ),
      child: const Center(
        child: FractionallySizedBox(
          widthFactor: .5,
          heightFactor: .5,
          child: FittedBox(
            child: Icon(F.gameController, color: Colors.white70),
          ),
        ),
      ),
    );
    Widget art;
    if (game.bundled case final String path) {
      art = Image.asset(path, fit: BoxFit.cover, alignment: alignment);
    } else if (game.localCover case final String path) {
      art = SvgPicture.asset(
        path,
        fit: BoxFit.cover,
        alignment: alignment,
        errorBuilder: (_, _, _) => fallback(),
      );
    } else if (uri == null || !context.read<Environment>().permits(uri)) {
      art = fallback();
    } else if (uri.path.endsWith('.svg')) {
      art = SvgPicture.network(
        uri.toString(),
        fit: BoxFit.cover,
        alignment: alignment,
        placeholderBuilder: (_) => fallback(),
        errorBuilder: (_, _, _) => fallback(),
      );
    } else {
      art = Image.network(
        uri.toString(),
        fit: BoxFit.cover,
        alignment: alignment,
        errorBuilder: (_, _, _) => fallback(),
        frameBuilder: (_, c, frame, sync) => sync
            ? c
            : AnimatedOpacity(
                opacity: frame == null ? 0 : 1,
                duration: const Duration(milliseconds: 300),
                child: c,
              ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox.expand(child: art),
    );
  }
}

class Sparks extends StatefulWidget {
  const Sparks({super.key});
  @override
  State<Sparks> createState() => _SparksState();
}

class _SparksState extends State<Sparks> with SingleTickerProviderStateMixin {
  late final AnimationController pulse = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      pulse.stop();
    } else if (!pulse.isAnimating) {
      pulse.repeat();
    }
  }

  @override
  void dispose() {
    pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(child: CustomPaint(painter: _Twinkles(pulse))),
  );
}

class _Twinkles extends CustomPainter {
  _Twinkles(this.pulse) : super(repaint: pulse);
  final Animation<double> pulse;
  @override
  void paint(Canvas c, Size size) {
    final p = Paint();
    for (var i = 0; i < 19; i++) {
      final t = pulse.value * math.pi * 2;
      final energy = math
          .pow((math.sin(t * (1 + i % 3) + i * 1.86) + 1) / 2, 4)
          .toDouble();
      final offset = Offset(
        ((i * .6167 + .12) % 1) * size.width,
        ((i * .214 + .035) % 1) * size.height * .68 + math.sin(t + i) * 5,
      );
      p.color = Colors.white.withValues(alpha: energy * .82);
      final a = (3 + i % 6) * energy;
      c.drawCircle(offset, a * .22, p);
      c.drawPath(
        Path()
          ..moveTo(offset.dx, offset.dy - a)
          ..lineTo(offset.dx + a * .18, offset.dy - a * .15)
          ..lineTo(offset.dx + a, offset.dy)
          ..lineTo(offset.dx + a * .18, offset.dy + a * .15)
          ..lineTo(offset.dx, offset.dy + a)
          ..lineTo(offset.dx - a * .18, offset.dy + a * .15)
          ..lineTo(offset.dx - a, offset.dy)
          ..lineTo(offset.dx - a * .18, offset.dy - a * .15)
          ..close(),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_Twinkles old) => old.pulse != pulse;
}
