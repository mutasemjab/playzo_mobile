import '../../domain/peer_link.dart';
import '../../ui/kit.dart';
import '../play/game_surface.dart';
import 'chat.dart';
import 'conversation.dart';
import 'live_page.dart';
import 'watch_cubit.dart';

class WatchPage extends StatelessWidget {
  const WatchPage(this.player, this.link, {super.key});
  final LivePlayer player;
  final PeerLink link;
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) =>
        WatchCubit(context.read<Live>(), link, player)..start(),
    child: const _Watch(),
  );
}

class _Watch extends StatelessWidget {
  const _Watch();
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<WatchCubit>();
    final l = context.l, name = cubit.player.name;
    return BlocBuilder<WatchCubit, WatchState>(
      builder: (context, state) => SurfacePage(
        name,
        switch (state.phase) {
          WatchPhase.waiting => Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 20),
              Text(l.waitingFor(name), textAlign: TextAlign.center),
            ],
          ),
          WatchPhase.watching => Column(
            children: [
              Expanded(
                flex: 3,
                child: switch (state.game) {
                  final String game => OriginalSurface(
                    game,
                    key: ValueKey(game),
                    loaded: cubit.replay,
                    message: (_) {},
                    feed: cubit.frames,
                  ),
                  null => Zero(l.hostIdle),
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        state.game == null
                            ? l.hostIdle
                            : originalName(context, state.game!),
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: context.muted, fontSize: 12),
                      ),
                    ),
                    BlocBuilder<Conversation, Talk>(
                      bloc: state.talk,
                      builder: (context, talk) => Icon(
                        talk.peerMic ? F.microphone : I.microphoneSlash,
                        size: 15,
                        color: talk.peerMic ? context.accent : context.muted,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                  child: ChatBox(state.talk!),
                ),
              ),
            ],
          ),
          final phase => Zero(switch (phase) {
            WatchPhase.declined => l.watchDeclined,
            WatchPhase.busy => l.watchBusy,
            WatchPhase.failed => l.connectionFailed,
            _ => l.watchEnded,
          }, icon: I.eyeSlash),
        },
        actions: [
          if (state.phase == WatchPhase.watching)
            IconButton(
              tooltip: l.report,
              icon: const Icon(I.flag),
              onPressed: () async {
                await cubit.leave(report: true);
                if (context.mounted) context.notify(l.reported);
              },
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l.leave),
          ),
        ],
      ),
    );
  }
}
