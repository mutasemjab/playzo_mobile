import '../../data/packaged_catalog.dart';
import '../../domain/game_names.dart';
import '../../domain/peer_link.dart';
import '../../ui/kit.dart';
import '../account/account_bloc.dart';
import '../account/auth.dart';
import '../settings/settings_cubit.dart';
import 'demo_page.dart';
import 'watch_page.dart';

String originalName(BuildContext context, String slug) => context.ar
    ? Originals.labels[slug]!
    : GameNames.games[context.lang]![slug]!.name;

class WatchSwitch extends StatelessWidget {
  const WatchSwitch({super.key});
  @override
  Widget build(BuildContext context) => SwitchListTile(
    secondary: const Icon(I.eye),
    title: Text(context.l.allowWatch),
    subtitle: Text('${context.l.allowWatchHint} ${context.l.liveListed}'),
    value: context.select((SettingsCubit s) => s.state.live),
    onChanged: context.read<SettingsCubit>().watchable,
  );
}

class LivePage extends StatefulWidget {
  const LivePage({super.key});
  @override
  State<LivePage> createState() => _LivePageState();
}

class _LivePageState extends State<LivePage> {
  final room = LoadCubit<LiveRoom>();
  late final demos = (Originals.labels.keys.toList()..shuffle()).take(6);

  @override
  void initState() {
    super.initState();
    reload();
  }

  Future<void> reload() async {
    if (context.read<AccountBloc>().state.value != null) {
      await room.run(context.read<Live>().players, retain: true);
    }
  }

  @override
  void dispose() {
    room.close();
    super.dispose();
  }

  Future<void> watch(LivePlayer player, PeerServers servers) async {
    await context.pushPage(
      WatchPage(player, context.read<LinkFactory>()(servers)),
    );
    if (mounted) reload();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final signedIn = context.select((AccountBloc b) => b.state.value != null);
    return SurfacePage(
      l.live,
      RefreshIndicator(
        onRefresh: reload,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
          children: [
            if (!signedIn)
              ActionButton(l.signIn, () async {
                if (await requirePlayer(context) && mounted) reload();
              })
            else ...[
              const Panel(padding: 3, child: WatchSwitch()),
              const SizedBox(height: 14),
              BlocBuilder<LoadCubit<LiveRoom>, AsyncState<LiveRoom>>(
                bloc: room,
                builder: (context, state) {
                  final data = state.value;
                  if (data == null && state.problem == null) {
                    return const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (data == null || data.players.isEmpty) {
                    return Zero(
                      data == null
                          ? context.explain(state.problem)
                          : l.liveEmpty,
                      icon: I.eye,
                      retry: reload,
                    );
                  }
                  return Column(
                    children: [
                      for (final player in data.players)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: context.accent,
                            foregroundColor: context.colors.onPrimary,
                            child: Text(
                              player.name.characters.first.toUpperCase(),
                            ),
                          ),
                          title: Text(
                            player.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle:
                              Originals.labels.containsKey(player.original)
                              ? Text(originalName(context, player.original!))
                              : null,
                          trailing: const Icon(I.eye),
                          onTap: () => watch(player, data.connection),
                        ),
                    ],
                  );
                },
              ),
            ],
            SectionTitle(l.demoTitle, trailing: const Icon(I.robot)),
            Text(l.demoHint, style: TextStyle(color: context.muted)),
            const SizedBox(height: 8),
            for (final slug in demos)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: context.card,
                  foregroundColor: context.accent,
                  child: const Icon(I.robot),
                ),
                title: Text(originalName(context, slug)),
                subtitle: Text(l.robot),
                trailing: const Icon(F.playCircle),
                onTap: () => context.pushPage(DemoPage(slug)),
              ),
          ],
        ),
      ),
    );
  }
}
