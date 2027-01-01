import 'dart:async';

import '../../ui/kit.dart';
import '../play/player.dart';
import 'catalog_bloc.dart';
import 'details.dart';

class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key, this.recent = false});
  final bool recent;
  @override
  Widget build(BuildContext context) => SurfacePage(
    recent ? context.l.recent : context.l.favorites,
    BlocProvider(
      create: (ctx) => CatalogBloc.linked(ctx.read<CatalogBloc>())
        ..add(Browse(Query(shelf: recent ? Shelf.recent : Shelf.favorites))),
      child: Explore(shelf: recent ? Shelf.recent : Shelf.favorites),
    ),
  );
}

class Explore extends StatefulWidget {
  const Explore({this.shelf = Shelf.feed, super.key});
  final Shelf shelf;
  @override
  State<Explore> createState() => _ExploreState();
}

class _ExploreState extends State<Explore> {
  final search = TextEditingController();
  Timer? timer;
  int? category;
  @override
  void dispose() {
    timer?.cancel();
    search.dispose();
    super.dispose();
  }

  void browse() {
    timer?.cancel();
    context.read<CatalogBloc>().add(
      Browse(
        Query(
          shelf: widget.shelf,
          category: category,
          search: search.text.trim(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final categories =
        context.watch<LoadCubit<List<Category>>>().state.value ?? [];
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.shelf == Shelf.feed) ...[
            Text(l.discover, style: context.heading(30)),
            const SizedBox(height: 16),
            TextField(
              controller: search,
              decoration: InputDecoration(
                hintText: l.search,
                prefixIcon: const Icon(I.magnifyingGlass),
                suffixIcon: search.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(I.x),
                        onPressed: () {
                          setState(search.clear);
                          browse();
                        },
                      ),
              ),
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => browse(),
              onChanged: (_) {
                setState(() {});
                timer?.cancel();
                timer = Timer(const Duration(milliseconds: 340), browse);
              },
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                spacing: 8,
                children: [
                  Pill(
                    l.all,
                    filled: category == null,
                    onTap: () {
                      setState(() => category = null);
                      browse();
                    },
                  ),
                  for (final c in categories)
                    Pill(
                      c.label(context.lang),
                      filled: c.id == category,
                      onTap: () {
                        setState(() => category = c.id);
                        browse();
                      },
                    ),
                ],
              ),
            ),
          ],
          Expanded(
            child: BlocBuilder<CatalogBloc, CatalogState>(
              builder: (context, state) {
                if (state.games.isEmpty) {
                  if (state.busy) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state.problem != null) {
                    return Zero(
                      context.explain(state.problem),
                      icon: I.wifiSlash,
                      retry: browse,
                    );
                  }
                  return Zero(
                    l.empty,
                    hint: widget.shelf == Shelf.recent
                        ? l.emptyRecent
                        : widget.shelf == Shelf.favorites
                        ? l.emptyFavorites
                        : l.emptySearch,
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async {
                    browse();
                    await context.read<CatalogBloc>().stream.firstWhere(
                      (s) => !s.busy,
                    );
                  },
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverGrid.builder(
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 245,
                              mainAxisExtent: 228,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 14,
                            ),
                        itemCount: state.games.length,
                        itemBuilder: (ctx, i) {
                          final g = state.games[i];
                          return Entrance(
                            key: ValueKey(g.id),
                            delay: (i % 6) * 35,
                            child: TapScale(
                              onTap: () => launchGame(
                                context,
                                g,
                                source: context.read<CatalogBloc>(),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(23),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    Cover(g, alignment: Alignment.topCenter),
                                    const DecoratedBox(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Colors.transparent,
                                            Colors.transparent,
                                            Color(0xf0070818),
                                          ],
                                          stops: [0, .45, 1],
                                        ),
                                      ),
                                    ),
                                    PositionedDirectional(
                                      top: 9,
                                      end: 9,
                                      child: FavoriteButton(
                                        g,
                                        glass: true,
                                        size: 39,
                                      ),
                                    ),
                                    PositionedDirectional(
                                      start: 13,
                                      end: 11,
                                      bottom: 14,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            g.label(context),
                                            style: const TextStyle(
                                              fontFamily: 'Outfit',
                                              fontSize: 19,
                                              height: 1.2,
                                              color: Colors.white,
                                              fontWeight: FontWeight.w800,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            g.category.label(context.lang),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: state.more
                              ? TextButton(
                                  onPressed: state.busy
                                      ? null
                                      : () => context.read<CatalogBloc>().add(
                                          LoadMore(),
                                        ),
                                  child: Text(
                                    state.problem == null ? l.more : l.retry,
                                  ),
                                )
                              : null,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
