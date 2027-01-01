import 'package:video_player/video_player.dart';

import '../../ui/kit.dart';
import '../../core/environment.dart';
import '../../data/packaged_catalog.dart';
import '../account/auth.dart';
import '../arena/arena.dart';
import '../play/player.dart';
import 'catalog_bloc.dart';
import 'sharing.dart';

Future<void> showDetails(BuildContext context, Game game) {
  final list = context.read<CatalogBloc>();
  return context.pushPage(
    BlocProvider.value(value: list, child: DetailsPage(game)),
  );
}

class FavoriteButton extends StatefulWidget {
  const FavoriteButton(
    this.game, {
    super.key,
    this.glass = false,
    this.size = 46,
    this.changed,
  });
  final Game game;
  final bool glass;
  final double size;
  final ValueChanged<Game>? changed;
  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  late final CardCubit task;

  @override
  void initState() {
    super.initState();
    task = CardCubit(context.read<Catalog>());
  }

  @override
  void dispose() {
    task.close();
    super.dispose();
  }

  Future<void> toggle() async {
    if (task.state.busy || !await requirePlayer(context) || !mounted) return;
    final fresh = await task.favorite(widget.game);
    if (!mounted) return;
    if (fresh == null) {
      context.notify(context.explain(task.state.problem));
      return;
    }
    context.read<CatalogBloc>().add(UpdateCard(fresh));
    widget.changed?.call(fresh);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.game.localPreview) return const SizedBox.shrink();
    final saved = widget.game.favorite;
    return RoundButton(
      saved ? F.bookmarkSimple : I.bookmarkSimple,
      saved ? context.l.removeFavorite : context.l.addFavorite,
      toggle,
      color: saved ? Palette.gold : null,
      glass: widget.glass,
      size: widget.size,
    );
  }
}

class DetailsPage extends StatefulWidget {
  const DetailsPage(this.game, {super.key});
  final Game game;
  @override
  State<DetailsPage> createState() => _DetailsPageState();
}

class _DetailsPageState extends State<DetailsPage> {
  final page = LoadCubit<GamePage>();
  late final CardCubit actions;
  @override
  void initState() {
    super.initState();
    actions = CardCubit(context.read<Catalog>());
    reload();
  }

  Future<void> reload() async {
    final value = await page.run(
      () => context.read<Catalog>().details(widget.game.id),
      retain: true,
    );
    if (mounted && value != null) {
      context.read<CatalogBloc>().add(UpdateCard(value.game));
    }
  }

  @override
  void dispose() {
    page.close();
    actions.close();
    super.dispose();
  }

  Future<void> rate(Game g, int value) async {
    if (!await requirePlayer(context) || !mounted || actions.state.busy) return;
    final fresh = await actions.rate(g, g.mine == value ? 0 : value);
    if (!mounted) return;
    if (fresh == null) {
      context.notify(context.explain(actions.state.problem));
      return;
    }
    context.read<CatalogBloc>().add(UpdateCard(fresh));
    await reload();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return SurfacePage(
      l.about,
      AsyncBody(page, reload, (data) {
        final game = data.game;
        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
          children: [
            Entrance(
              child: AspectRatio(
                aspectRatio: 1.27,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Cover(
                      game,
                      radius: 26,
                      alignment: const Alignment(0, -.46),
                    ),
                    PositionedDirectional(
                      end: 14,
                      top: 14,
                      child: FavoriteButton(
                        game,
                        glass: true,
                        changed: (_) => reload(),
                      ),
                    ),
                    if (!game.localPreview)
                      PositionedDirectional(
                        end: 14,
                        bottom: 14,
                        child: RoundButton(
                          I.shareFat,
                          l.share,
                          () => shareGame(context, game),
                          glass: true,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(game.label(context), style: context.heading(30)),
            const SizedBox(height: 7),
            Text(
              game.subtitle(context),
              style: TextStyle(color: context.muted, height: 1.65),
            ),
            if (Originals.labels.containsKey(game.original)) ...[
              const SizedBox(height: 12),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Pill(
                  l.offlineReady,
                  icon: F.lightning,
                  accent: context.accent,
                ),
              ),
            ],
            const SizedBox(height: 16),
            ActionButton(l.playNow, () async {
              await launchGame(context, game, queue: [game, ...data.similar]);
              if (mounted) reload();
            }, icon: F.play),
            if (game.preview != null &&
                context.read<Environment>().permits(game.preview!))
              TextButton.icon(
                onPressed: () => context.pushPage(_Video(game.preview!)),
                icon: const Icon(I.filmStrip),
                label: Text(l.video),
              ),
            const SizedBox(height: 16),
            if (game.localPreview)
              Text(l.previewRound, style: TextStyle(color: context.muted))
            else
              Stats([
                (I.gameController, '${game.plays}', l.plays),
                if (!game.external)
                  (I.trophy, game.high?.toString() ?? '—', l.highScore),
                (F.star, game.rating?.toStringAsFixed(1) ?? '—', l.rating),
              ]),
            if (!game.localPreview && !game.external)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(F.ranking, color: context.accent),
                title: Text(l.leaderboard),
                subtitle: Text(
                  game.signed ? l.verified : l.unverified,
                  style: TextStyle(color: context.muted, fontSize: 12),
                ),
                trailing: Icon(context.rtl ? P.caretLeft : P.caretRight),
                onTap: () => rankingPage(context, game),
              ),
            if (!game.localPreview)
              Panel(
                child: Column(
                  children: [
                    Text(l.rate, style: context.heading(16)),
                    const SizedBox(height: 5),
                    FittedBox(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (int i = 1; i <= 5; i++)
                            IconButton(
                              tooltip: '$i / 5',
                              onPressed: () => rate(game, i),
                              icon: Icon(
                                i <= (game.mine ?? 0) ? F.star : I.star,
                                size: 30,
                                color: i <= (game.mine ?? 0)
                                    ? Palette.gold
                                    : context.muted,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            if (data.challenges.isNotEmpty) SectionTitle(l.arena),
            for (final c in data.challenges) ChallengeTile(c, game: game),
            if (data.similar.isNotEmpty) SectionTitle(l.similar),
            for (final other in data.similar)
              GameRow(other, () => showDetails(context, other)),
          ],
        );
      }),
    );
  }
}

class GameRow extends StatelessWidget {
  const GameRow(this.game, this.tap, {super.key});
  final Game game;
  final VoidCallback tap;
  @override
  Widget build(BuildContext context) => TapScale(
    onTap: tap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          SizedBox(
            width: 58,
            height: 65,
            child: Cover(game, radius: 15, alignment: Alignment.topCenter),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  game.label(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  game.category.label(context.lang),
                  style: TextStyle(fontSize: 12, color: context.muted),
                ),
              ],
            ),
          ),
          Icon(F.playCircle, color: context.accent, size: 27),
        ],
      ),
    ),
  );
}

class _Video extends StatefulWidget {
  const _Video(this.url);
  final Uri url;
  @override
  State<_Video> createState() => _VideoState();
}

class _VideoState extends State<_Video> {
  late final controller = VideoPlayerController.networkUrl(widget.url);
  late final Future<void> ready = controller.initialize();
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SurfacePage(
    context.l.video,
    FutureBuilder(
      future: ready,
      builder: (context, snapshot) {
        if (snapshot.hasError) return Zero(context.l.unsupported);
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        return Center(
          child: AspectRatio(
            aspectRatio: controller.value.aspectRatio,
            child: Stack(
              fit: StackFit.expand,
              children: [
                VideoPlayer(controller),
                ValueListenableBuilder(
                  valueListenable: controller,
                  builder: (context, value, _) => GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => value.isPlaying
                        ? controller.pause()
                        : controller.play(),
                    child: Center(
                      child: value.isPlaying
                          ? const SizedBox.shrink()
                          : const Icon(
                              F.playCircle,
                              size: 66,
                              color: Colors.white,
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
