import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../ui/kit.dart';
import '../account/auth.dart';

Future<void> shareGame(
  BuildContext context,
  Game game, {
  String? sessionId,
}) async {
  if (!await requirePlayer(context) || !context.mounted) return;
  final task = LoadCubit<ShareCard>();
  task.run(() => context.read<Catalog>().share(game.id, sessionId: sessionId));
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 22),
        child: BlocBuilder<LoadCubit<ShareCard>, AsyncState<ShareCard>>(
          bloc: task,
          builder: (context, state) {
            final card = state.value;
            if (state.problem != null) {
              return Text(context.explain(state.problem));
            }
            if (card == null) {
              return const SizedBox(
                height: 150,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final text = '${game.name} · ${card.message}\n${card.url}';
            Future<void> copy() async {
              try {
                await Clipboard.setData(ClipboardData(text: text));
                if (ctx.mounted) {
                  ctx.notify(ctx.l.copied);
                  Navigator.pop(ctx);
                }
              } catch (_) {
                if (ctx.mounted) ctx.notify(ctx.l.storage);
              }
            }

            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox.square(
                    dimension: 90,
                    child: Cover(
                      game,
                      radius: 23,
                      alignment: Alignment.topCenter,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(game.name, style: context.heading()),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(card.message, textAlign: TextAlign.center),
                  ),
                  SelectableText(
                    card.url.toString(),
                    textDirection: TextDirection.ltr,
                    maxLines: 2,
                    style: TextStyle(color: context.muted, fontSize: 12),
                  ),
                  const SizedBox(height: 16),
                  ActionButton(context.l.share, () async {
                    final box = context.findRenderObject() as RenderBox;
                    try {
                      final result = await SharePlus.instance.share(
                        ShareParams(
                          text: text,
                          subject: game.name,
                          sharePositionOrigin:
                              box.localToGlobal(Offset.zero) & box.size,
                          mailToFallbackEnabled: false,
                        ),
                      );
                      if (result.status == ShareResultStatus.unavailable &&
                          ctx.mounted) {
                        await copy();
                      }
                    } catch (_) {
                      if (ctx.mounted) await copy();
                    }
                  }, icon: P.shareFat),
                  TextButton.icon(
                    onPressed: copy,
                    icon: const Icon(P.copy),
                    label: Text(context.l.copy),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    ),
  );
  await task.close();
}
