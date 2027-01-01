import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart' as links;

import '../../core/environment.dart';
import '../../data/packaged_catalog.dart';
import '../../ui/kit.dart';
import '../account/account_bloc.dart';
import '../account/auth.dart';
import '../catalog/catalog_bloc.dart';
import '../catalog/sharing.dart';
import '../live/host_bar.dart';
import '../live/host_cubit.dart';
import '../settings/settings_cubit.dart';
import 'game_bar.dart';
import 'game_surface.dart';
import 'play_bloc.dart';

/// Opens [game] directly. Swiping up continues with [queue], then [source],
/// then the main feed, so a single search result is not a dead end.
Future<void> launchGame(
  BuildContext context,
  Game game, {
  Challenge? challenge,
  String? code,
  List<Game> queue = const [],
  CatalogBloc? source,
}) => Navigator.of(context).push<void>(
  PageRouteBuilder(
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (_, _, _) => BlocProvider.value(
      value: source ?? context.read<CatalogBloc>(),
      child: ReelPage(
        game,
        challenge: challenge,
        code: code,
        queue: queue,
        rest: Navigator.of(context).context.read<CatalogBloc>().state.games,
      ),
    ),
    transitionsBuilder: (_, animation, _, child) => SlideTransition(
      position: Tween(
        begin: const Offset(0, 1),
        end: Offset.zero,
      ).chain(CurveTween(curve: Curves.easeOutCubic)).animate(animation),
      child: child,
    ),
  ),
);

class ReelPage extends StatefulWidget {
  const ReelPage(
    this.game, {
    this.challenge,
    this.code,
    this.queue = const [],
    this.rest = const [],
    super.key,
  });
  final Game game;
  final Challenge? challenge;
  final String? code;
  final List<Game> queue, rest;
  @override
  State<ReelPage> createState() => _ReelPageState();
}

class _ReelPageState extends State<ReelPage> {
  late final List<Game> games = [widget.game];
  Animation<double>? entrance;
  bool entered = false;

  void _merge(List<Game> more) {
    final seen = games.map((game) => game.id).toSet();
    games.addAll(more.where((game) => seen.add(game.id)));
  }

  @override
  void initState() {
    super.initState();
    _merge(widget.queue);
    final source = context.read<CatalogBloc>().state.games;
    // Keep the order of the list the player came from.
    final at = source.indexWhere((game) => game.id == widget.game.id);
    if (at >= 0) _merge(source.sublist(at + 1));
    _merge(source);
    _merge(widget.rest);
  }

  // The round starts once the screen below has closed its own.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (entrance != null) return;
    entrance = ModalRoute.of(context)!.animation!..addStatusListener(_enter);
    _enter(entrance!.status);
  }

  void _enter(AnimationStatus status) {
    if (entered || status != AnimationStatus.completed) return;
    setState(() => entered = true);
  }

  @override
  void dispose() {
    entrance?.removeStatusListener(_enter);
    super.dispose();
  }

  void _changed(int index) {
    final source = context.read<CatalogBloc>();
    if (games.length - index <= 3 &&
        !source.isClosed &&
        source.state.more &&
        !source.state.busy) {
      source.add(LoadMore());
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xff0d0e14),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: context.l.dismiss,
                    onPressed: () => Navigator.pop(context),
                    color: Colors.white,
                    icon: const Icon(P.caretDown),
                  ),
                  if (widget.challenge case final Challenge challenge)
                    Expanded(
                      child: Text(
                        '${context.challengeName(challenge)} · ${context.l.target} ${challenge.target}',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Palette.lime),
                      ),
                    ),
                ],
              ),
              Expanded(
                child: BlocListener<CatalogBloc, CatalogState>(
                  listener: (_, state) => setState(() => _merge(state.games)),
                  child: ReelView(
                    games: games,
                    enabled: entered,
                    challenge: widget.challenge,
                    code: widget.code,
                    changed: _changed,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Vertical pages of games. Only the settled page plays.
class ReelView extends StatefulWidget {
  const ReelView({
    required this.games,
    this.pages,
    this.enabled = true,
    this.endless = true,
    this.challenge,
    this.code,
    this.changed,
    this.offline,
    super.key,
  });
  final List<Game> games;
  final PageController? pages;
  final bool enabled, endless;

  /// Applies to the first page only.
  final Challenge? challenge;
  final String? code;
  final ValueChanged<int>? changed;
  final VoidCallback? offline;
  @override
  State<ReelView> createState() => _ReelViewState();
}

class _ReelViewState extends State<ReelView> {
  late final pages = widget.pages ?? PageController(keepPage: false);
  late final AppLifecycleListener lifecycle;
  int settled = 0;
  bool hidden = false;

  @override
  void initState() {
    super.initState();
    lifecycle = AppLifecycleListener(
      onHide: () => setState(() => hidden = true),
      onShow: () => setState(() => hidden = false),
    );
  }

  @override
  void dispose() {
    lifecycle.dispose();
    if (widget.pages == null) pages.dispose();
    super.dispose();
  }

  void go(int by) {
    final target = settled + by;
    if (!pages.hasClients || target < 0) return;
    pages.animateToPage(
      target,
      duration: const Duration(milliseconds: 330),
      curve: Curves.easeOutCubic,
    );
  }

  bool settle(ScrollEndNotification note) {
    final metrics = note.metrics;
    if (note.depth != 0 || metrics is! PageMetrics) return false;
    final page = metrics.page?.round() ?? 0;
    if (page != settled) {
      setState(() => settled = page);
      if (!kIsWeb) HapticFeedback.selectionClick();
      widget.changed?.call(page % widget.games.length);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final games = widget.games;
    // Covered routes and hidden tabs have their tickers disabled.
    final visible = !hidden && TickerMode.valuesOf(context).enabled;
    return NotificationListener<ScrollEndNotification>(
      onNotification: settle,
      child: PageView.builder(
        scrollDirection: Axis.vertical,
        controller: pages,
        pageSnapping: false, // _ReelPhysics snaps.
        physics: _ReelPhysics(() => settled),
        allowImplicitScrolling: true,
        itemCount: games.length == 1 || !widget.endless ? games.length : null,
        itemBuilder: (context, index) {
          final game = games[index % games.length];
          return ReelCard(
            key: ValueKey((index, game.id)),
            game,
            active: visible && widget.enabled && index == settled,
            near: visible && (index == settled || index == settled + 1),
            challenge: index == 0 ? widget.challenge : null,
            code: index == 0 ? widget.code : null,
            go: go,
            offline: widget.offline,
          );
        },
      ),
    );
  }
}

/// A busy phone can report a swipe with no speed or the opposite one, and the
/// stock physics then returns to the same game. The finger's last direction wins.
class _ReelPhysics extends PageScrollPhysics {
  const _ReelPhysics(this.settled, {super.parent});
  final int Function() settled;

  @override
  _ReelPhysics applyTo(ScrollPhysics? ancestor) =>
      _ReelPhysics(settled, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    final slow = toleranceFor(position).velocity;
    final moved = position is PageMetrics ? position.page! - settled() : 0.0;
    final towards = moved > 0
        ? ScrollDirection.reverse
        : ScrollDirection.forward;
    final swiped =
        moved.abs() > .12 &&
        moved.abs() < 1 &&
        position is ScrollPosition &&
        position.userScrollDirection == towards;
    return super.createBallisticSimulation(
      position,
      swiped ? moved.sign * math.max(velocity.abs(), slow * 2) : velocity,
    );
  }
}

class ReelCard extends StatefulWidget {
  const ReelCard(
    this.game, {
    required this.active,
    required this.near,
    required this.go,
    this.challenge,
    this.code,
    this.offline,
    super.key,
  });
  final Game game;
  final bool active, near;
  final Challenge? challenge;
  final String? code;
  final ValueChanged<int> go;
  final VoidCallback? offline;
  @override
  State<ReelCard> createState() => _ReelCardState();
}

class _ReelCardState extends State<ReelCard> {
  late Game game = widget.game;
  int run = 0;

  void restart() => setState(() => run++);

  @override
  void didUpdateWidget(ReelCard old) {
    super.didUpdateWidget(old);
    if (!identical(old.game, widget.game)) game = widget.game;
    // Leaving ends the round, so coming back starts a new one.
    if (old.active && !widget.active) run++;
  }

  void changed(Game value) {
    setState(() => game = value);
    final list = context.read<CatalogBloc>();
    if (!list.isClosed) list.add(UpdateCard(value));
  }

  @override
  Widget build(BuildContext context) {
    final own = _own(context, game);
    final host = widget.active ? context.watch<HostCubit>().state : null;
    return ColoredBox(
      color: const Color(0xff0d0e14),
      child: Column(
        children: [
          Expanded(
            // Other companies' games load only when the player reaches them.
            child: widget.active || (widget.near && own)
                ? _Stage(
                    game,
                    key: ValueKey(run),
                    active: widget.active,
                    challenge: widget.challenge,
                    code: widget.code,
                    replay: restart,
                    go: widget.go,
                    offline: widget.offline,
                  )
                : Cover(game, alignment: const Alignment(0, -.66)),
          ),
          if (game.mentogames) _ProviderCredit(game),
          // The height never changes, so the game is not resized mid-round.
          Container(
            height: 62,
            padding: const EdgeInsetsDirectional.only(start: 14, end: 4),
            child: host != null && host.seat != Seat.empty
                ? HostBar(host)
                : GameBar(
                    game,
                    changed: changed,
                    restart: restart,
                    next: !own || kIsWeb ? () => widget.go(1) : null,
                  ),
          ),
        ],
      ),
    );
  }
}

bool _own(BuildContext context, Game game) =>
    game.original != null ||
    game.url.origin == context.read<Environment>().api.origin;

/// One round. A new key is a new round.
class _Stage extends StatefulWidget {
  const _Stage(
    this.game, {
    required this.active,
    required this.replay,
    required this.go,
    this.challenge,
    this.code,
    this.offline,
    super.key,
  });
  final Game game;
  final bool active;
  final Challenge? challenge;
  final String? code;
  final VoidCallback replay;
  final ValueChanged<int> go;
  final VoidCallback? offline;
  @override
  State<_Stage> createState() => _StageState();
}

class _StageState extends State<_Stage> {
  final feed = StreamController<String>.broadcast();
  late final PlayBloc bloc;
  late final HostCubit host = context.read<HostCubit>();
  bool loaded = false;

  @override
  void initState() {
    super.initState();
    final game = widget.game;
    final signedIn =
        !game.localPreview && context.read<AccountBloc>().state.value != null;
    bloc = PlayBloc(
      context.read<Arena>(),
      context.read<Catalog>(),
      context.read<RoundQueue>(),
      game,
      signedIn: signedIn,
      challenge: widget.challenge,
      code: widget.code,
      host: host,
      live:
          signedIn &&
          game.original != null &&
          context.read<SettingsCubit>().state.live,
    );
    _begin();
  }

  @override
  void didUpdateWidget(_Stage old) {
    super.didUpdateWidget(old);
    if (!old.active) _begin();
  }

  void _begin() {
    if (!widget.active) return;
    context.read<Catalog>().seen(widget.game.id);
    bloc.arm();
    if (loaded) bloc.add(Loaded());
  }

  void _loaded() {
    loaded = true;
    if (widget.active) bloc.add(Loaded());
  }

  void _watch(bool on) => feed.add('{"type":"playzo:watch","on":$on}');

  @override
  void dispose() {
    bloc.close();
    feed.close();
    super.dispose();
  }

  void receive(String text) {
    if (!mounted) return;
    // On the web the game's frame receives touches before the page does.
    if (widget.active &&
        !widget.game.external &&
        text.contains('playzo:swipe')) {
      try {
        if (jsonDecode(text) case {
          'type': 'playzo:swipe',
          'direction': final int direction,
        }) {
          widget.go(direction.sign);
        }
      } on FormatException {
        return;
      }
      return;
    }
    bloc.message(text);
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.game, challenge = widget.challenge;
    if (!context.read<Environment>().permits(game.url)) {
      return Zero(context.l.unsupported, icon: P.warningCircle);
    }
    return MultiBlocListener(
      listeners: [
        BlocListener<PlayBloc, PlayState>(
          bloc: bloc,
          listener: (context, state) {
            if (state.result?.profile case final Player user) {
              context.read<AccountBloc>().add(Played(user));
              HapticFeedback.mediumImpact();
            }
            if (state.phase == Phase.playing && state.problem != null) {
              context.notify(context.explain(state.problem));
            }
            if (state.phase == Phase.playing &&
                host.state.seat == Seat.watching) {
              _watch(true);
            }
          },
        ),
        BlocListener<HostCubit, HostState>(
          listenWhen: (a, b) =>
              (a.seat == Seat.watching) != (b.seat == Seat.watching),
          listener: (_, state) => _watch(
            state.seat == Seat.watching && bloc.state.phase == Phase.playing,
          ),
        ),
      ],
      child: BlocBuilder<PlayBloc, PlayState>(
        bloc: bloc,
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
          void failed(Problem problem) => bloc.add(GameError(problem));
          return Stack(
            fit: StackFit.expand,
            children: [
              if (const [
                Phase.loading,
                Phase.starting,
                Phase.playing,
              ].contains(state.phase))
                if (Originals.labels.containsKey(game.original))
                  OriginalSurface(
                    game.original!,
                    loaded: _loaded,
                    message: receive,
                    failed: failed,
                    init: init,
                    feed: feed.stream,
                  )
                else
                  GameSurface(
                    url: game.bundled == null
                        ? game.url
                        : game.url.replace(
                            queryParameters: {
                              ...game.url.queryParameters,
                              'lang': context.ar ? 'ar' : 'en',
                              'embed': '1',
                            },
                          ),
                    external: !_own(context, game),
                    loaded: _loaded,
                    message: receive,
                    failed: failed,
                    init: init,
                  ),
              IgnorePointer(
                ignoring: playing,
                child: AnimatedOpacity(
                  opacity: playing ? 0 : 1,
                  duration: const Duration(milliseconds: 180),
                  child: switch (state.phase) {
                    Phase.complete => ColoredBox(
                      color: context.colors.surface,
                      child: _Score(
                        game,
                        state.result!,
                        widget.replay,
                        () => widget.go(1),
                      ),
                    ),
                    Phase.failed => ColoredBox(
                      color: context.colors.surface,
                      child: Column(
                        children: [
                          Expanded(
                            child: Zero(
                              context.explain(state.problem),
                              icon: P.warningCircle,
                              retry: widget.replay,
                            ),
                          ),
                          if (state.problem == Problem.offline &&
                              widget.offline != null)
                            Padding(
                              padding: const EdgeInsets.all(20),
                              child: ActionButton(
                                context.l.playOffline,
                                widget.offline,
                                icon: F.lightning,
                              ),
                            ),
                        ],
                      ),
                    ),
                    _ => Stack(
                      fit: StackFit.expand,
                      children: [
                        Cover(game, alignment: const Alignment(0, -.66)),
                        if (widget.active)
                          const Align(
                            alignment: Alignment.bottomCenter,
                            child: LinearProgressIndicator(
                              minHeight: 2,
                              color: Palette.lime,
                              backgroundColor: Colors.transparent,
                            ),
                          ),
                      ],
                    ),
                  },
                ),
              ),
            ],
          );
        },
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
              ] else if (result.offline) ...[
                Text(l.offlineRound, textAlign: TextAlign.center),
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
              const SizedBox(height: 14),
              const Icon(P.caretDoubleUp, size: 18, color: Palette.lime),
              Text(
                l.swipe,
                textAlign: TextAlign.center,
                style: TextStyle(color: context.muted, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
