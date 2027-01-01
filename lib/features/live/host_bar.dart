import '../../ui/kit.dart';
import 'chat.dart';
import 'conversation.dart';
import 'host_cubit.dart';

/// Replaces the game bar while someone asks to watch or is watching.
class HostBar extends StatelessWidget {
  const HostBar(this.state, {super.key});
  final HostState state;

  @override
  Widget build(BuildContext context) {
    final l = context.l, host = context.read<HostCubit>();
    final name = state.request!.name;
    Widget action(IconData icon, String label, VoidCallback tap, [Color? c]) =>
        IconButton(
          tooltip: label,
          onPressed: tap,
          color: c ?? Colors.white,
          icon: Icon(icon, size: 22),
        );
    Widget line(String text) => Expanded(
      child: Text(
        text,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: Colors.white, fontSize: 13),
      ),
    );
    return Semantics(
      liveRegion: true,
      child: Row(
        children: [
          const Icon(I.eye, color: Palette.lime, size: 20),
          const SizedBox(width: 9),
          ...switch (state.seat) {
            Seat.asking => [
              line(l.wantsWatch(name)),
              action(I.flag, l.report, () {
                host.remove(report: true);
                context.notify(l.reported);
              }),
              action(P.x, l.decline, host.remove),
              action(P.check, l.accept, () async {
                if (!await host.accept() && context.mounted) {
                  context.notify(l.connectionFailed);
                }
              }, Palette.lime),
            ],
            Seat.watching => [
              Expanded(
                child: BlocBuilder<Conversation, Talk>(
                  bloc: state.talk,
                  builder: (context, talk) => Text(
                    talk.lines.isEmpty || talk.lines.last.mine
                        ? l.watchedBy(name)
                        : '$name: ${talk.lines.last.text}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ),
              ),
              IconTheme.merge(
                data: const IconThemeData(color: Colors.white),
                child: MicButton(state.talk!),
              ),
              action(I.chatCircle, l.openChat, () => _chat(context)),
              action(P.x, l.removeViewer, host.remove, Palette.pink),
            ],
            _ => [
              line(l.wantsWatch(name)),
              const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ],
          },
        ],
      ),
    );
  }

  void _chat(BuildContext context) {
    final host = context.read<HostCubit>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheet) => BlocConsumer<HostCubit, HostState>(
        bloc: host,
        listener: (context, state) {
          if (state.talk == null) Navigator.pop(sheet);
        },
        builder: (context, state) => state.talk == null
            ? const SizedBox.shrink()
            : Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  0,
                  16,
                  12 + MediaQuery.viewInsetsOf(sheet).bottom,
                ),
                child: SizedBox(
                  height: 340,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              state.request!.name,
                              style: context.heading(18),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () {
                              host.remove(report: true);
                              context.notify(context.l.reported);
                            },
                            icon: const Icon(I.flag, size: 18),
                            label: Text(context.l.report),
                          ),
                        ],
                      ),
                      Expanded(child: ChatBox(state.talk!)),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
