import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../../ui/kit.dart';
import '../account/auth.dart';
import '../account/account_bloc.dart';
import '../live/live_page.dart';
import '../notifications/inbox.dart';
import '../notifications/notice_cubit.dart';
import '../play/player.dart';
import 'catalog_bloc.dart';
import 'details.dart';
import 'explore.dart';

class Feed extends StatefulWidget {
  const Feed({super.key});
  @override
  State<Feed> createState() => _FeedState();
}

class _FeedState extends State<Feed> {
  PageController pages = PageController(keepPage: false);
  int selected = 0;
  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  void select(int i, CatalogState state) {
    if (selected == i) return;
    setState(() => selected = i);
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
    if (!kIsWeb) HapticFeedback.selectionClick();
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
        if (state.games.isEmpty && pages.hasClients) {
          // A new list starts from its first game.
          selected = 0;
          pages.dispose();
          pages = PageController(keepPage: false);
        }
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
            SizedBox(
              height: wide ? 63 : 48,
              child: Row(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: Row(
                        children: [
                          for (final item in [
                            (Shelf.feed, l.forYou),
                            (Shelf.originals, l.originals),
                            (Shelf.trending, l.trending),
                            (Shelf.everyone, l.everyone),
                          ])
                            _ShelfTab(
                              item.$2,
                              selected: category == item.$1,
                              onTap: () => browse(item.$1),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (!wide) const _Shortcuts(),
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
                        ReelView(
                          key: ValueKey((category, pages)),
                          games: games,
                          pages: pages,
                          endless: !state.more,
                          changed: (i) => select(i, state),
                          offline: () => browse(Shelf.originals),
                        ),
                        if (state.busy)
                          const Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: LinearProgressIndicator(minHeight: 2),
                          ),
                      ],
                    ),
            ),
            if (wide) const SizedBox(height: 20),
          ],
        );
        if (!wide) return content;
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
                    const _Shortcuts(),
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

class _Shortcuts extends StatelessWidget {
  const _Shortcuts();
  @override
  Widget build(BuildContext context) {
    final signedIn = context.select((AccountBloc b) => b.state.value != null);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          RoundButton(
            I.eye,
            context.l.live,
            () => context.pushPage(const LivePage()),
            size: 38,
          ),
          if (signedIn && context.read<NoticeCubit?>() != null)
            const NoticeBell(),
          RoundButton(I.bookmarkSimple, context.l.favorites, () async {
            if (await requirePlayer(context) && context.mounted) {
              context.pushPage(const LibraryPage());
            }
          }, size: 38),
        ],
      ),
    );
  }
}

class _ShelfTab extends StatelessWidget {
  const _ShelfTab(this.title, {required this.selected, required this.onTap});
  final String title;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    child: TapScale(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: TextStyle(
                fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                color: selected ? context.ink : context.muted,
                fontSize: context.ar ? 13 : 15,
              ),
            ),
            const SizedBox(height: 4),
            AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              width: selected ? 23 : 0,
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
  );
}
