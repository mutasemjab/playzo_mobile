import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../../ui/kit.dart';
import '../account/auth.dart';
import '../account/account_bloc.dart';
import '../arena/arena.dart';
import '../notifications/inbox.dart';
import '../notifications/notice_cubit.dart';
import '../settings/settings_cubit.dart';
import '../play/player.dart';
import 'catalog_bloc.dart';
import 'details.dart';
import 'explore.dart';
import 'sharing.dart';

class Feed extends StatefulWidget {
  const Feed({super.key});
  @override
  State<Feed> createState() => _FeedState();
}

class _FeedState extends State<Feed> {
  final PageController pages = PageController();
  int selected = 0;
  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  void select(int i, CatalogState state) {
    if (selected == i) return;
    setState(() => selected = i);
    if (!kIsWeb) HapticFeedback.selectionClick();
    warm(i, state);
    if (state.games.length - i <= 3 && state.more && !state.busy) {
      context.read<CatalogBloc>().add(LoadMore());
    }
  }

  void warm(int i, CatalogState state) {
    if (state.games.length > 1) {
      Cover.warm(context, state.games[(i + 1) % state.games.length]);
    }
  }

  void browse(Shelf category) {
    if (pages.hasClients) pages.jumpToPage(0);
    selected = 0;
    context.read<CatalogBloc>().add(Browse(Query(shelf: category)));
  }

  void go(int next) {
    if (pages.hasClients) {
      pages.animateToPage(
        next,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1030;
    final l = context.l;
    return BlocConsumer<CatalogBloc, CatalogState>(
      listener: (context, state) {
        if (state.games.isNotEmpty) {
          warm(selected, state);
          if (state.problem != null) {
            context.notify(context.explain(state.problem));
          }
        }
        if (state.games.isEmpty) selected = 0;
      },
      builder: (context, state) {
        final games = state.games;
        final category = state.query.shelf;
        final current = selected.clamp(
          0,
          (games.length - 1).clamp(0, games.length),
        );
        final content = Column(
          children: [
            if (!wide) const _Header(),
            SizedBox(
              height: wide ? 63 : 46,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (final item in [
                    (Shelf.feed, l.forYou, F.sparkle),
                    (Shelf.originals, l.originals, F.lightning),
                    (Shelf.trending, l.trending, F.fire),
                    (Shelf.everyone, l.everyone, F.usersThree),
                  ])
                    Flexible(
                      flex: item.$1 == Shelf.everyone ? 7 : 5,
                      child: Semantics(
                        selected: category == item.$1,
                        child: TapScale(
                          onTap: () => browse(item.$1),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      item.$3,
                                      size: 17,
                                      color: category == item.$1
                                          ? context.accent
                                          : context.muted,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      item.$2,
                                      style: TextStyle(
                                        fontWeight: category == item.$1
                                            ? FontWeight.w800
                                            : FontWeight.w500,
                                        color: category == item.$1
                                            ? context.ink
                                            : context.muted,
                                        fontSize: context.ar ? 13 : 15,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 6),
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 240),
                                width: item.$1 == category ? 23 : 0,
                                height: 3,
                                decoration: BoxDecoration(
                                  color: context.accent,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: games.isEmpty
                  ? state.busy
                        ? const Center(child: CircularProgressIndicator())
                        : state.problem != null
                        ? Zero(
                            context.explain(state.problem),
                            icon: P.wifiSlash,
                            retry: () => browse(category),
                          )
                        : Zero(
                            l.empty,
                            hint: category == Shelf.everyone
                                ? l.emptySearch
                                : null,
                            retry: () => browse(Shelf.feed),
                          )
                  : Stack(
                      children: [
                        PageView.builder(
                          key: ValueKey(category),
                          scrollDirection: Axis.vertical,
                          controller: pages,
                          onPageChanged: (i) => select(i % games.length, state),
                          itemCount: games.length == 1
                              ? 1
                              : state.more
                              ? games.length
                              : null,
                          itemBuilder: (context, index) {
                            final game = games[index % games.length];
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 4,
                                horizontal: 2,
                              ),
                              child: GamePoster(
                                key: ValueKey(game.id),
                                game: game,
                                games: games,
                                position: index % games.length,
                                mode: category,
                              ),
                            );
                          },
                        ),
                        if (state.busy)
                          const Positioned(
                            left: 26,
                            right: 26,
                            bottom: 3,
                            child: LinearProgressIndicator(minHeight: 2),
                          ),
                      ],
                    ),
            ),
            if (!wide && games.length > 1)
              TapScale(
                onTap: () => go(
                  ((pages.hasClients ? pages.page : null)?.round() ?? 0) + 1,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(P.caretDoubleUp, size: 14, color: context.muted),
                        const SizedBox(width: 7),
                        Text(
                          l.swipe,
                          style: TextStyle(
                            fontSize: 11,
                            color: context.muted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            if (wide) const SizedBox(height: 20),
          ],
        );
        if (!wide) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: content,
          );
        }
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Center(
                child: AspectRatio(aspectRatio: .615, child: content),
              ),
            ),
            const SizedBox(width: 28),
            SizedBox(
              width: 245,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _Header(iconsOnly: true),
                    if (games.isNotEmpty) ...[
                      SectionTitle(l.queue),
                      for (var j = 1; j < games.length && j <= 5; j++)
                        Builder(
                          builder: (_) {
                            final i = (j + current) % games.length;
                            return GameRow(
                              games[i],
                              () => go(
                                ((pages.hasClients ? pages.page : null)
                                            ?.round() ??
                                        0) +
                                    j,
                              ),
                            );
                          },
                        ),
                      const SizedBox(height: 22),
                      Text(
                        l.swipe,
                        style: TextStyle(color: context.muted, fontSize: 13),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          RoundButton(
                            P.caretUp,
                            l.play,
                            () => pages.previousPage(
                              duration: const Duration(milliseconds: 350),
                              curve: Curves.easeOut,
                            ),
                          ),
                          const SizedBox(width: 12),
                          RoundButton(
                            P.caretDown,
                            l.nextGame,
                            () => pages.nextPage(
                              duration: const Duration(milliseconds: 350),
                              curve: Curves.easeOut,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({this.iconsOnly = false});
  final bool iconsOnly;
  @override
  Widget build(BuildContext context) {
    final user = context.select((AccountBloc bloc) => bloc.state.value);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 6),
      child: Row(
        children: [
          if (!iconsOnly)
            const Expanded(
              flex: 3,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Brand(size: 29),
              ),
            ),
          if (user != null) ...[
            Flexible(
              flex: iconsOnly ? 2 : 1,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Pill(
                  '${user.coins}',
                  icon: F.coins,
                  accent: context.dark ? Palette.gold : context.accent,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          if (user != null && context.read<NoticeCubit?>() != null) ...[
            const NoticeBell(),
            const SizedBox(width: 8),
          ],
          RoundButton(
            context.dark ? I.sun : I.moonStars,
            context.l.darkMode,
            () => context.read<SettingsCubit>().theme(!context.dark),
            size: 42,
          ),
          const SizedBox(width: 9),
          RoundButton(I.bookmarkSimple, context.l.favorites, () async {
            if (await requirePlayer(context) && context.mounted) {
              context.pushPage(const LibraryPage());
            }
          }, size: 42),
        ],
      ),
    );
  }
}

class GamePoster extends StatelessWidget {
  const GamePoster({
    super.key,
    required this.game,
    required this.games,
    required this.position,
    required this.mode,
  });
  final Game game;
  final List<Game> games;
  final int position;
  final Shelf mode;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final ranking = mode == Shelf.everyone;
    void details() => showDetails(context, game);
    return ClipRRect(
      borderRadius: BorderRadius.circular(31),
      child: LayoutBuilder(
        builder: (context, box) {
          final small = box.maxHeight < 460 || box.maxWidth < 340;
          final tiny = box.maxHeight < 335;
          final spacing = small ? 13.0 : 20.0;
          return Stack(
            fit: StackFit.expand,
            children: [
              GestureDetector(
                onTap: details,
                child: Cover(game, alignment: const Alignment(0, -.66)),
              ),
              const IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x66090919),
                        Colors.transparent,
                        Colors.transparent,
                        Color(0x9a08091c),
                        Color(0xf4080919),
                        Color(0xff0c0b1a),
                      ],
                      stops: [0, .14, .4, .63, .88, 1],
                    ),
                  ),
                ),
              ),
              const Sparks(),
              PositionedDirectional(
                top: spacing,
                start: spacing,
                end: spacing,
                child: Row(
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xa317142e),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              F.gameController,
                              color: Palette.lime,
                              size: 18,
                            ),
                            const SizedBox(width: 7),
                            Flexible(
                              child: Text(
                                game.category.label(context.ar),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (games.length > 1)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: Colors.black38,
                        ),
                        child: Text(
                          '${position + 1}  /  ${games.length}',
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(
                            fontFamily: 'Outfit',
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              PositionedDirectional(
                end: spacing,
                bottom: tiny
                    ? 70
                    : small
                    ? 85
                    : 105,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: small ? 8 : 11,
                  children: [
                    FavoriteButton(game, glass: true),
                    if (!tiny && !game.external && !game.localPreview)
                      RoundButton(
                        I.trophy,
                        l.leaderboard,
                        () => rankingPage(context, game),
                        glass: true,
                      ),
                    if (!game.localPreview)
                      RoundButton(
                        I.shareFat,
                        l.shareGame,
                        () => shareGame(context, game),
                        glass: true,
                      ),
                  ],
                ),
              ),
              PositionedDirectional(
                bottom: spacing,
                start: spacing,
                end: spacing,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 56),
                      child: TapScale(
                        onTap: details,
                        label: l.about,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (!tiny)
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  children: [
                                    Icon(
                                      ranking ? F.usersThree : F.flagCheckered,
                                      size: 17,
                                      color: Palette.lime,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      ranking
                                          ? '${game.audience}  ${l.dailyPlayers}'
                                          : game.external
                                          ? 'Mentogames'
                                          : '${l.target}  ${game.target} ${l.points}',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    if (game.rating != null) ...[
                                      const SizedBox(width: 14),
                                      const Icon(
                                        F.star,
                                        color: Palette.gold,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        game.rating!.toStringAsFixed(1),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    game.label(context),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily:
                                          context.ar && game.original != null
                                          ? 'Alexandria'
                                          : 'Outfit',
                                      fontWeight: FontWeight.w900,
                                      fontSize: small
                                          ? 27
                                          : context.ar && game.original != null
                                          ? 31
                                          : 39,
                                      color: Colors.white,
                                      height: 1.14,
                                      letterSpacing:
                                          game
                                              .label(context)
                                              .contains(RegExp('[ء-ي]'))
                                          ? 0
                                          : -1.3,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(
                                  I.info,
                                  color: Colors.white70,
                                  size: 19,
                                ),
                              ],
                            ),
                            if (!tiny) ...[
                              const SizedBox(height: 6),
                              Text(
                                game.subtitle(context),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: context.ar ? 13 : 15,
                                  height: 1.5,
                                  color: const Color(0xffe2e1ef),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: small ? 12 : 20),
                    ActionButton(
                      l.playNow,
                      () => playFromCard(context, game, games),
                      icon: F.play,
                      lime: true,
                    ),
                  ],
                ),
              ),
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(31),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: .12),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

Future<void> playFromCard(
  BuildContext context,
  Game game,
  List<Game> games,
) async {
  final bloc = context.read<CatalogBloc>();
  await launchGame(
    context,
    game,
    queue: games,
    extendQueue: (remaining) {
      final state = bloc.state;
      if (remaining <= 3 && !bloc.isClosed && state.more && !state.busy) {
        bloc.add(LoadMore());
      }
      return state.games;
    },
  );
  if (!context.mounted || bloc.isClosed) return;
  try {
    final fresh = await bloc.catalog.details(game.id);
    if (!bloc.isClosed) bloc.add(UpdateCard(fresh.game));
  } catch (_) {
    return;
  }
}
