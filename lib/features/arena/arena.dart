import 'dart:async';

import '../../ui/kit.dart';
import '../account/account_bloc.dart';
import '../play/player.dart';

class ArenaPage extends StatefulWidget {
  const ArenaPage({super.key});
  @override
  State<ArenaPage> createState() => _ArenaPageState();
}

class _ArenaPageState extends State<ArenaPage> {
  late final task = PagedCubit<Challenge>(context.read<Arena>().competitions)
    ..refresh();
  @override
  void dispose() {
    task.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(l.arena, style: context.heading(29))),
              RoundButton(I.arrowClockwise, l.retry, task.refresh),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: AsyncBody(task, task.refresh, (data) {
              if (data.items.isEmpty) {
                return Zero(l.emptyArena, icon: I.trophy, retry: task.refresh);
              }
              return RefreshIndicator(
                onRefresh: task.refresh,
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: data.items.length + 1,
                  itemBuilder: (context, i) {
                    if (i == data.items.length) {
                      return data.more
                          ? TextButton(
                              onPressed: task.more,
                              child: Text(l.more),
                            )
                          : const SizedBox(height: 10);
                    }
                    return Entrance(
                      delay: (i % 4) * 60,
                      child: ChallengeTile(data.items[i]),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class ChallengeTile extends StatefulWidget {
  const ChallengeTile(this.challenge, {super.key, this.game});
  final Challenge challenge;
  final Game? game;
  @override
  State<ChallengeTile> createState() => _ChallengeTileState();
}

class _ChallengeTileState extends State<ChallengeTile> {
  final task = LoadCubit<GamePage>();
  late final Timer timer;
  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(minutes: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    task.close();
    timer.cancel();
    super.dispose();
  }

  Future<void> open({bool board = false}) async {
    if (task.state.busy) return;
    final c = widget.challenge;
    final game =
        widget.game ??
        (await task.run(() => context.read<Catalog>().details(c.gameId)))?.game;
    if (!mounted) return;
    if (game == null) {
      context.notify(context.explain(task.state.problem));
      return;
    }
    if (board) {
      rankingPage(context, game, challenge: c);
    } else {
      launchGame(context, game, challenge: c);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.challenge, l = context.l;
    final (icon, first, second) = switch (c.type) {
      'sprint' => (F.timer, const Color(0xffeb5065), const Color(0xff98235e)),
      'weekly' => (
        F.crownSimple,
        const Color(0xff0a9da2),
        const Color(0xff11536e),
      ),
      _ => (F.trophy, const Color(0xff8853f4), const Color(0xff4422a7)),
    };
    final left = c.endsAt.difference(DateTime.now());
    final time = left.inDays > 0
        ? '${left.inDays}${l.day} ${left.inHours % 24}${l.hour}'
        : '${left.inHours}${l.hour} ${left.inMinutes % 60}${l.minute}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 17),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: LinearGradient(
            colors: [first, second],
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: Stack(
            children: [
              PositionedDirectional(
                end: -23,
                top: 5,
                child: Transform.rotate(
                  angle: context.rtl ? -.25 : .25,
                  child: Icon(
                    icon,
                    color: Colors.white.withValues(alpha: .14),
                    size: 180,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: DefaultTextStyle.merge(
                  style: const TextStyle(color: Colors.white),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(icon, color: Colors.white, size: 20),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              context.challengeName(c),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          Text(
                            left.isNegative ? l.ended : '${l.left} $time',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 17),
                      Text(
                        c.gameName ?? widget.game?.name ?? '',
                        style: const TextStyle(
                          fontSize: 28,
                          fontFamily: 'Outfit',
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${l.target}  ${c.target} ${l.points}${c.seconds == null ? '' : '   •   ${c.seconds}${l.second}'}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child:
                                BlocBuilder<
                                  LoadCubit<GamePage>,
                                  AsyncState<GamePage>
                                >(
                                  bloc: task,
                                  builder: (context, state) =>
                                      FilledButton.icon(
                                        style: FilledButton.styleFrom(
                                          backgroundColor: Colors.white,
                                          foregroundColor: Palette.ink,
                                          minimumSize: const Size(80, 46),
                                          shape: const StadiumBorder(),
                                        ),
                                        onPressed: left.isNegative || state.busy
                                            ? null
                                            : () => open(),
                                        icon: const Icon(F.play, size: 18),
                                        label: Text(l.playNow),
                                      ),
                                ),
                          ),
                          const SizedBox(width: 10),
                          RoundButton(
                            I.ranking,
                            l.leaderboard,
                            () => open(board: true),
                            glass: true,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void rankingPage(
  BuildContext context,
  Game game, {
  Challenge? challenge,
  String? code,
}) {
  context.pushPage(_Leaderboard(game, challenge, code));
}

class _Leaderboard extends StatefulWidget {
  const _Leaderboard(this.game, this.challenge, this.code);
  final Game game;
  final Challenge? challenge;
  final String? code;
  @override
  State<_Leaderboard> createState() => _LeaderboardState();
}

class _LeaderboardState extends State<_Leaderboard> {
  String? country;
  late final task = PagedCubit<Entry>(
    (page) => context.read<Arena>().ranking(
      widget.game.id,
      challengeId: widget.challenge?.id,
      code: widget.code,
      country: country,
      page: page,
    ),
  )..refresh();
  @override
  void dispose() {
    task.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final location = context.select((AccountBloc b) => b.state.value?.country);
    return SurfacePage(
      l.leaderboard,
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            GameBanner(
              widget.game,
              subtitle: widget.challenge != null
                  ? context.challengeName(widget.challenge!)
                  : widget.game.signed
                  ? l.verified
                  : l.unverified,
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Pill(
                  l.world,
                  icon: I.globeHemisphereWest,
                  filled: country == null,
                  onTap: () {
                    setState(() => country = null);
                    task.refresh();
                  },
                ),
                Pill(
                  location ?? l.myCountry,
                  icon: I.flag,
                  filled: country != null,
                  onTap: () {
                    if (location == null) {
                      context.notify(l.chooseCountry);
                      return;
                    }
                    setState(() => country = location);
                    task.refresh();
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: AsyncBody(task, task.refresh, (data) {
                if (data.items.isEmpty) {
                  return Zero(l.emptyBoard, icon: I.trophy);
                }
                return RefreshIndicator(
                  onRefresh: task.refresh,
                  child: ListView(
                    children: [
                      for (final row in data.items)
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 4,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: row.rank <= 3
                                ? const [
                                    Palette.gold,
                                    Color(0xffc2cad8),
                                    Color(0xffdf997c),
                                  ][row.rank - 1]
                                : context.card,
                            foregroundColor: row.rank <= 3
                                ? Palette.ink
                                : context.ink,
                            child: Text(
                              '${row.rank}',
                              style: context.heading(16),
                            ),
                          ),
                          title: Text(row.name),
                          subtitle: row.title == null ? null : Text(row.title!),
                          trailing: Text(
                            '${row.score}',
                            style: context.heading(18),
                          ),
                        ),
                      if (data.more)
                        TextButton(onPressed: task.more, child: Text(l.more)),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class GameBanner extends StatelessWidget {
  const GameBanner(this.game, {required this.subtitle, super.key});
  final Game game;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Panel(
    child: Row(
      children: [
        SizedBox.square(
          dimension: 67,
          child: Cover(game, alignment: Alignment.topCenter, radius: 17),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(game.name, style: context.heading(20)),
              const SizedBox(height: 5),
              Text(
                subtitle,
                style: TextStyle(fontSize: 12, color: context.muted),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
