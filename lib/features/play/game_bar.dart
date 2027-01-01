import '../../ui/kit.dart';
import '../account/account_bloc.dart';
import '../account/auth.dart';
import '../arena/arena.dart';
import '../catalog/details.dart';
import '../catalog/sharing.dart';

/// Like, save and share below the running game.
class GameBar extends StatefulWidget {
  const GameBar(
    this.game, {
    required this.changed,
    required this.restart,
    this.next,
    super.key,
  });
  final Game game;
  final ValueChanged<Game> changed;
  final VoidCallback restart;

  /// Shown where the game itself receives every swipe.
  final VoidCallback? next;
  @override
  State<GameBar> createState() => _GameBarState();
}

class _GameBarState extends State<GameBar> {
  bool busy = false;

  // The icon changes at once. Nothing opens over the round.
  Future<void> mark({bool? liked, bool? favorite}) async {
    if (busy) return;
    final l = context.l, before = widget.game;
    if (context.read<AccountBloc>().state.value == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l.joinHint),
            duration: const Duration(seconds: 3),
            persist: false,
            action: SnackBarAction(
              label: l.signIn,
              onPressed: () {
                if (mounted) requirePlayer(context);
              },
            ),
          ),
        );
      return;
    }
    busy = true;
    widget.changed(before.mark(liked: liked, favorite: favorite));
    try {
      await context.read<Catalog>().save(
        before.id,
        liked: liked,
        favorite: favorite,
      );
    } catch (error) {
      if (!mounted) return;
      widget.changed(before);
      context.notify(context.explain(problemOf(error)));
    } finally {
      busy = false;
    }
  }

  void more() {
    final l = context.l, game = widget.game;
    Widget row(
      BuildContext sheet,
      IconData icon,
      String title,
      VoidCallback go,
    ) => ListTile(
      leading: Icon(icon),
      title: Text(title),
      onTap: () {
        Navigator.pop(sheet);
        go();
      },
    );
    showModalBottomSheet<void>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            row(sheet, I.arrowClockwise, l.restart, widget.restart),
            if (!game.external && !game.localPreview)
              row(
                sheet,
                I.trophy,
                l.leaderboard,
                () => rankingPage(context, game),
              ),
            row(sheet, I.info, l.about, () => showDetails(context, game)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.game, l = context.l;
    Widget action(
      IconData icon,
      String label,
      VoidCallback tap, {
      Color color = Colors.white,
      int? count,
    }) => Tooltip(
      message: label,
      child: TapScale(
        label: label,
        onTap: tap,
        child: SizedBox(
          width: 44,
          height: 56,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 25),
              if (count != null && count > 0)
                FittedBox(
                  child: Text(
                    _short(count),
                    style: const TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    return Row(
      children: [
        if (widget.next != null)
          action(
            P.caretDoubleUp,
            l.nextGame,
            widget.next!,
            color: Palette.lime,
          ),
        Expanded(
          child: TapScale(
            onTap: () => showDetails(context, game),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  game.label(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  game.category.label(context.lang),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
        if (!game.localPreview) ...[
          action(
            game.liked ? F.heart : I.heart,
            game.liked ? l.unlike : l.like,
            () => mark(liked: !game.liked),
            color: game.liked ? Palette.pink : Colors.white,
            count: game.likes,
          ),
          action(
            game.favorite ? F.bookmarkSimple : I.bookmarkSimple,
            game.favorite ? l.removeFavorite : l.addFavorite,
            () => mark(favorite: !game.favorite),
            color: game.favorite ? Palette.gold : Colors.white,
          ),
          action(I.shareFat, l.share, () => shareGame(context, game)),
        ],
        action(I.dotsThree, l.options, more),
      ],
    );
  }

  static String _short(int n) => n < 1000
      ? '$n'
      : n < 1000000
      ? '${(n / 1000).toStringAsFixed(n < 10000 ? 1 : 0)}K'
      : '${(n / 1000000).toStringAsFixed(1)}M';
}
