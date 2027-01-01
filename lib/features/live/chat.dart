import '../../ui/kit.dart';
import 'conversation.dart';

class MicButton extends StatelessWidget {
  const MicButton(this.talk, {super.key});
  final Conversation talk;
  @override
  Widget build(BuildContext context) => BlocBuilder<Conversation, Talk>(
    bloc: talk,
    builder: (context, state) => IconButton(
      tooltip: state.mic ? context.l.micOff : context.l.micOn,
      color: state.mic ? context.accent : null,
      icon: Icon(state.mic ? F.microphone : I.microphoneSlash),
      onPressed: () async {
        if (!await talk.toggleMic() && context.mounted) {
          context.notify(context.l.micDenied);
        }
      },
    ),
  );
}

class ChatBox extends StatefulWidget {
  const ChatBox(this.talk, {super.key});
  final Conversation talk;
  @override
  State<ChatBox> createState() => _ChatBoxState();
}

class _ChatBoxState extends State<ChatBox> {
  final input = TextEditingController();
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  void send() {
    widget.talk.say(input.text);
    input.clear();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: BlocBuilder<Conversation, Talk>(
          bloc: widget.talk,
          builder: (context, state) => ListView.builder(
            reverse: true,
            padding: const EdgeInsets.symmetric(vertical: 6),
            itemCount: state.lines.length,
            itemBuilder: (context, i) {
              final line = state.lines[state.lines.length - 1 - i];
              return Align(
                alignment: line.mine
                    ? AlignmentDirectional.centerEnd
                    : AlignmentDirectional.centerStart,
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 3),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 8,
                  ),
                  constraints: const BoxConstraints(maxWidth: 290),
                  decoration: BoxDecoration(
                    color: line.mine
                        ? context.accent.withValues(alpha: .2)
                        : context.card,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(line.text),
                ),
              );
            },
          ),
        ),
      ),
      Row(
        children: [
          Expanded(
            child: TextField(
              controller: input,
              maxLength: Conversation.maxLength,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => send(),
              decoration: InputDecoration(
                hintText: context.l.writeMessage,
                counterText: '',
              ),
            ),
          ),
          MicButton(widget.talk),
          IconButton(
            tooltip: context.l.writeMessage,
            onPressed: send,
            icon: const Icon(I.paperPlane),
          ),
        ],
      ),
    ],
  );
}
