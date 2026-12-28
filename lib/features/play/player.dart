import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart' as links;

import '../../core/environment.dart';
import '../../data/packaged_catalog.dart';
import '../../ui/kit.dart';
import '../account/account_bloc.dart';
import '../account/auth.dart';
import '../catalog/sharing.dart';
import 'play_bloc.dart';
import 'game_surface.dart';

Future<void> launchGame(
  BuildContext context,
  Game game, {
  Challenge? challenge,
  String? code,
  List<Game> queue = const [],
  List<Game> Function(int remaining)? extendQueue,
}) async {
  // Signing in rebuilds feed cards. The overlay remains mounted across that refresh.
  final host = Navigator.of(context).overlay!.context;
  final env = context.read<Environment>();
  var games = queue.any((g) => g.id == game.id) ? queue : [game, ...queue];
  var index = games.indexWhere((g) => g.id == game.id);
  var target = challenge;
  while (true) {
    if (!host.mounted) return;
    final active = games[index];
    final updated = extendQueue?.call(games.length - index);
    if (updated != null &&
        updated.length > games.length &&
        updated[index].id == active.id) {
      games = updated;
    }
    if (!env.permits(active.url)) {
      host.notify(host.l.unsupported);
      return;
    }
    final next = games.length > 1 ? games[(index + 1) % games.length] : null;
    if (next != null) Cover.warm(host, next);
    String? markup;
    if (active.original case final String slug
        when Originals.labels.containsKey(slug)) {
      try {
        markup = await Originals.document(slug, arabic: host.ar);
      } catch (_) {
        if (host.mounted) host.notify(host.l.unsupported);
        return;
      }
    }
    if (!host.mounted) return;
    final action = await host.pushPage<int>(
      BlocProvider(
        create: (context) => PlayBloc(
          context.read<Arena>(),
          context.read<Catalog>(),
          context.read<RoundQueue>(),
          active,
          signedIn:
              !active.localPreview &&
              context.read<AccountBloc>().state.value != null,
          challenge: target,
          code: target == null ? null : code,
        ),
        child: PlayerPage(active, next, markup: markup),
      ),
    );
    if (action == null || (action != 0 && next == null)) break;
    if (action != 0) target = null;
    index = (index + action) % games.length;
  }
}

class PlayerPage extends StatefulWidget {
  const PlayerPage(this.game, this.next, {this.markup, super.key});
  final String? markup;
  final Game game;
  final Game? next;
  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> {
  bool leaving = false;
  double drag = 0;
  late final AppLifecycleListener lifecycle;
  @override
  void initState() {
    super.initState();
    lifecycle = AppLifecycleListener(
      onHide: () {
        if (mounted && context.read<PlayBloc>().state.phase == Phase.playing) {
          exit();
        }
      },
    );
  }

  @override
  void dispose() {
    lifecycle.dispose();
    super.dispose();
  }

  void exit([int? action]) {
    if (leaving || !ModalRoute.of(context)!.isCurrent) return;
    leaving = true;
    context.read<PlayBloc>().add(Leave());
    Navigator.pop(context, action);
  }

  void receive(String text) {
    if (!mounted || leaving) return;
    if ((widget.game.bundled != null || widget.markup != null) &&
        text.contains('playzo:swipe')) {
      try {
        final json = jsonDecode(text);
        if (json is Map &&
            json['type'] == 'playzo:swipe' &&
            widget.next != null) {
          exit(json['direction'] == -1 ? -1 : 1);
          return;
        }
      } on FormatException {
        return;
      }
    }
    context.read<PlayBloc>().message(text);
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    final bloc = context.read<PlayBloc>();
    final challenge = bloc.challenge;
    Uri launchUrl(Game item) => item.bundled == null
        ? item.url
        : item.url.replace(
            queryParameters: {
              ...item.url.queryParameters,
              'lang': context.ar ? 'ar' : 'en',
              'embed': '1',
            },
          );
    final env = context.read<Environment>();
    final next = widget.next;
    // Prefetch only first-party documents. External games load on demand.
    final hint =
        next != null &&
            next.original == null &&
            env.permits(next.url) &&
            next.url.origin == env.api.origin
        ? launchUrl(next)
        : null;
    return Scaffold(
      backgroundColor: const Color(0xff0d0e14),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: BlocConsumer<PlayBloc, PlayState>(
              listener: (context, state) {
                if (state.result?.profile case final Player user) {
                  context.read<AccountBloc>().add(Played(user));
                  HapticFeedback.mediumImpact();
                }
                if (state.phase == Phase.playing && state.problem != null) {
                  context.notify(context.explain(state.problem));
                }
              },
              builder: (context, state) {
                final playing = state.phase == Phase.playing;
                final init = playing
                    ? jsonEncode({
                        'type': 'playzo:init',
                        'id': state.round?.id,
                        'progress': state.round?.progress,
                        if (challenge != null)
                          'challenge': {
                            'id': challenge.id,
                            'target': challenge.target,
                            'time_limit': challenge.seconds,
                            'type': challenge.type,
                          },
                      })
                    : null;
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          RoundButton(
                            P.x,
                            context.l.dismiss,
                            exit,
                            glass: true,
                            size: 42,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  game.label(context),
                                  style: const TextStyle(
                                    fontFamily: 'Outfit',
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (game.localPreview)
                                  Text(
                                    context.l.previewRound,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: Colors.white70,
                                    ),
                                  ),
                                if (challenge != null)
                                  Text(
                                    '${context.challengeName(challenge)} · ${context.l.target} ${challenge.target}',
                                    style: const TextStyle(
                                      color: Palette.lime,
                                      fontSize: 12,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          RoundButton(
                            P.arrowClockwise,
                            context.l.playAgain,
                            () => exit(0),
                            glass: true,
                            size: 42,
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(22),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if ([
                              Phase.loading,
                              Phase.starting,
                              Phase.playing,
                            ].contains(state.phase))
                              GameSurface(
                                url: launchUrl(game),
                                markup: widget.markup,
                                prefetch: hint,
                                loaded: () => bloc.add(Loaded()),
                                message: receive,
                                init: init,
                              ),
                            if (!playing)
                              ColoredBox(
                                color: context.colors.surface,
                                child: switch (state.phase) {
                                  Phase.complete => _Score(
                                    game,
                                    state.result!,
                                    () => exit(0),
                                    () => exit(widget.next == null ? 0 : 1),
                                  ),
                                  Phase.failed => Zero(
                                    context.explain(state.problem),
                                    icon: P.warningCircle,
                                    retry: () => exit(0),
                                  ),
                                  _ => Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Cover(game),
                                      const ColoredBox(
                                        color: Color(0x99000000),
                                      ),
                                      Center(
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const CircularProgressIndicator(
                                              color: Palette.lime,
                                            ),
                                            const SizedBox(height: 16),
                                            Text(
                                              state.phase == Phase.submitting
                                                  ? context.l.saving
                                                  : context.l.loading,
                                              style: const TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                },
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (game.external) _ProviderCredit(game),
                    if (widget.next case final Game next)
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onVerticalDragStart: (_) => drag = 0,
                        onVerticalDragUpdate: (d) => drag += d.delta.dy,
                        onVerticalDragEnd: (d) {
                          final velocity = d.primaryVelocity ?? 0;
                          if (drag.abs() >= 32 || velocity.abs() >= 120) {
                            exit(
                              (drag.abs() >= 32 ? drag : velocity) < 0 ? 1 : -1,
                            );
                          }
                        },
                        onTap: () => exit(1),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 11,
                            horizontal: 17,
                          ),
                          child: Row(
                            children: [
                              SizedBox.square(
                                dimension: 44,
                                child: Cover(
                                  next,
                                  radius: 12,
                                  alignment: Alignment.topCenter,
                                ),
                              ),
                              const SizedBox(width: 11),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      context.l.nextGame,
                                      style: const TextStyle(
                                        color: Colors.white60,
                                        fontSize: 11,
                                      ),
                                    ),
                                    Text(
                                      next.label(context),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontFamily: 'Outfit',
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(P.caretDoubleUp, color: Palette.lime),
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _ProviderCredit extends StatelessWidget {
  const _ProviderCredit(this.game);
  final Game game;

  @override
  Widget build(BuildContext context) {
    Widget link(String text, String path) => TextButton(
      style: TextButton.styleFrom(
        foregroundColor: Palette.lime,
        minimumSize: const Size(40, 40),
        padding: const EdgeInsets.symmetric(horizontal: 5),
      ),
      onPressed: () async {
        try {
          if (await links.launchUrl(
            Uri.https('mentogames.com', path),
            mode: links.LaunchMode.externalApplication,
          )) {
            return;
          }
        } catch (_) {
          // Some devices have no browser.
        }
        if (context.mounted) context.notify(context.l.unsupported);
      },
      child: Text(
        text,
        style: const TextStyle(decoration: TextDecoration.underline),
      ),
    );
    return Directionality(
      textDirection: TextDirection.ltr,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Play', style: TextStyle(color: Colors.white)),
            link(game.name, '/game/${game.url.pathSegments.last}'),
            const Text('free on', style: TextStyle(color: Colors.white)),
            link('Mentogames.com', '/'),
          ],
        ),
      ),
    );
  }
}

class _Score extends StatelessWidget {
  const _Score(this.game, this.result, this.replay, this.afterLogin);
  final Game game;
  final Result result;
  final VoidCallback replay, afterLogin;
  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Entrance(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(F.trophy, size: 64, color: Palette.gold),
              const SizedBox(height: 10),
              Text(switch (result.won) {
                true => l.won,
                false => l.tryAgain,
                null => l.roundOver,
              }, style: context.heading()),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: result.score.toDouble()),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutQuart,
                builder: (_, v, _) => FittedBox(
                  child: Text(
                    '${v.round()}',
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontWeight: FontWeight.w900,
                      fontSize: 70,
                      color: context.accent,
                    ),
                  ),
                ),
              ),
              if (result.best != null)
                Text(
                  '${l.best}  ${result.best}',
                  style: TextStyle(color: context.muted),
                ),
              const SizedBox(height: 10),
              if (result.profile != null) ...[
                Text(
                  result.verified ? l.verified : l.unverified,
                  style: TextStyle(color: context.muted, fontSize: 12),
                ),
                if (result.xp > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Pill(
                      '\u2066+${result.xp}\u2069 ${l.xp}  ·  \u2066+${result.coins}\u2069 ${l.coins}',
                      icon: F.lightning,
                      accent: context.accent,
                    ),
                  ),
                if (result.score < game.max)
                  Padding(
                    padding: const EdgeInsets.only(top: 22),
                    child: ActionButton(
                      l.challengeFriend,
                      () =>
                          shareGame(context, game, sessionId: result.sessionId),
                      icon: P.shareFat,
                    ),
                  ),
              ] else if (game.localPreview) ...[
                Text(l.previewRound, textAlign: TextAlign.center),
              ] else ...[
                Text(l.joinRounds, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                ActionButton(l.signIn, () async {
                  if (await requirePlayer(context) && context.mounted) {
                    afterLogin();
                  }
                }),
              ],
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: replay,
                icon: const Icon(P.arrowClockwise),
                label: Text(l.playAgain),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
