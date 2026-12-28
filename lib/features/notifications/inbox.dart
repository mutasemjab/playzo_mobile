import 'dart:async';

import '../../domain/notices.dart';
import '../../ui/kit.dart';
import '../account/account_bloc.dart';
import '../play/player.dart';
import '../settings/settings_cubit.dart';
import 'notice_cubit.dart';

class NoticeHost extends StatefulWidget {
  const NoticeHost(this.child, {super.key});
  final Widget child;
  @override
  State<NoticeHost> createState() => _NoticeHostState();
}

class _NoticeHostState extends State<NoticeHost> {
  StreamSubscription<PushEvent>? events;
  AppLifecycleListener? lifecycle;
  late final center = context.read<NoticeCubit?>();
  @override
  void initState() {
    super.initState();
    events = center?.actions.listen(_receive);
    lifecycle = AppLifecycleListener(onResume: () => center?.resume());
    _bind();
  }

  void _bind() {
    final auth = context.read<AccountBloc>().state;
    if (!auth.busy) {
      center?.bind(
        auth.value?.id,
        context.read<SettingsCubit>().state.arabic ? 'ar' : 'en',
      );
    }
  }

  void _receive(PushEvent event) {
    if (!mounted || center == null) return;
    if (event.opened) {
      unawaited(openNotice(context, event.id));
      return;
    }
    final items = center!.state.items.where((item) => item.id == event.id);
    if (items.isEmpty) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            items.first.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: context.l.viewNotice,
            onPressed: () {
              if (mounted) unawaited(openNotice(context, event.id));
            },
          ),
        ),
      );
  }

  @override
  void dispose() {
    lifecycle?.dispose();
    events?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<AccountBloc, AsyncState<Player>>(
        listener: (_, state) => _bind(),
      ),
      BlocListener<SettingsCubit, Settings>(
        listenWhen: (a, b) => a.arabic != b.arabic,
        listener: (_, state) => _bind(),
      ),
    ],
    child: widget.child,
  );
}

Future<void> openNotice(BuildContext context, int id) async {
  try {
    // Resolve destinations through the player's own inbox, never a URL from a push payload.
    final item = await context.read<NoticeCubit>().read(id);
    if (!context.mounted || item == null) return;
    if (item.gameId == null) {
      await showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (ctx) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(25, 4, 25, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Brand(size: 24),
                const SizedBox(height: 22),
                Text(item.title, style: ctx.heading(22)),
                const SizedBox(height: 12),
                Text(
                  item.body,
                  style: const TextStyle(fontSize: 16, height: 1.65),
                ),
              ],
            ),
          ),
        ),
      );
      return;
    }
    final page = await context.read<Catalog>().details(item.gameId!);
    if (!context.mounted) return;
    final challenge = page.challenges
        .where((c) => c.id == item.challengeId)
        .firstOrNull;
    if (item.challengeId != null && challenge == null) {
      context.notify(context.l.expiredInvite);
    }
    await launchGame(
      context,
      page.game,
      challenge: challenge,
      queue: [page.game, ...page.similar],
    );
  } catch (e) {
    if (context.mounted) context.notify(context.explain(problemOf(e)));
  }
}

class NoticeBell extends StatelessWidget {
  const NoticeBell({super.key});
  @override
  Widget build(BuildContext context) {
    final count = context.select((NoticeCubit c) => c.state.unread);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        RoundButton(
          Icons.notifications_none_rounded,
          context.l.notices,
          () => context.pushPage(const Inbox()),
          size: 42,
        ),
        if (count > 0)
          PositionedDirectional(
            top: -2,
            end: -2,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: context.accent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  child: Text(
                    count > 99 ? '99+' : '$count',
                    textDirection: TextDirection.ltr,
                    style: TextStyle(
                      color: context.dark ? Palette.ink : Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class Inbox extends StatefulWidget {
  const Inbox({super.key});
  @override
  State<Inbox> createState() => _InboxState();
}

class _InboxState extends State<Inbox> {
  @override
  void initState() {
    super.initState();
    unawaited(context.read<NoticeCubit>().refresh());
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, center = context.read<NoticeCubit>();
    return BlocListener<AccountBloc, AsyncState<Player>>(
      listener: (ctx, auth) {
        if (auth.value == null &&
            !auth.busy &&
            ModalRoute.of(ctx)?.isCurrent == true) {
          Navigator.of(ctx).pop();
        }
      },
      child: SurfacePage(
        l.notices,
        BlocBuilder<NoticeCubit, NoticeState>(
          builder: (ctx, s) => RefreshIndicator(
            onRefresh: center.refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
              children: [
                if (center.supportsPush) ...[
                  _DeviceControls(s),
                  const SizedBox(height: 20),
                ],
                if (s.loading) const LinearProgressIndicator(),
                if (s.failed)
                  TextButton.icon(
                    onPressed: () => center.refresh(),
                    icon: const Icon(I.arrowClockwise),
                    label: Text(l.retry),
                  )
                else if (s.items.isEmpty && !s.loading)
                  Padding(
                    padding: const EdgeInsets.only(top: 58),
                    child: Zero(
                      l.noNotices,
                      icon: Icons.notifications_none_rounded,
                    ),
                  ),
                for (final item in s.items)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Entrance(child: _NoticeCard(item)),
                  ),
                if (s.more)
                  TextButton(
                    onPressed: s.loading
                        ? null
                        : () => center.refresh(more: true),
                    child: Text(l.more),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DeviceControls extends StatelessWidget {
  const _DeviceControls(this.state);
  final NoticeState state;
  @override
  Widget build(BuildContext context) {
    final center = context.read<NoticeCubit>(), l = context.l;
    return Panel(
      padding: 6,
      child: Column(
        children: [
          SwitchListTile(
            secondary: Icon(
              Icons.notifications_active_outlined,
              color: context.accent,
            ),
            title: Text(
              l.pushOn,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              l.pushHint,
              style: TextStyle(fontSize: 12, height: 1.6, color: context.muted),
            ),
            value: state.push,
            onChanged: state.saving ? null : center.setPush,
          ),
          if (state.push)
            SwitchListTile(
              secondary: const Icon(I.trophy),
              title: Text(l.pushChallenges),
              value: state.reminders,
              onChanged: state.saving ? null : center.setReminders,
            ),
          if (state.saving) const LinearProgressIndicator(),
          if (state.issue case final PushIssue issue)
            Padding(
              padding: const EdgeInsets.all(13),
              child: Text(switch (issue) {
                PushIssue.permission => l.pushDenied,
                PushIssue.configuration => l.pushUnavailable,
                PushIssue.connection => l.pushError,
              }, style: TextStyle(color: context.colors.error, height: 1.5)),
            ),
        ],
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard(this.item);
  final PlayerNotice item;
  @override
  Widget build(BuildContext context) {
    final icon = item.challengeId != null
        ? F.trophy
        : item.gameId != null
        ? F.gameController
        : I.envelope;
    final color = item.read ? context.muted : context.accent;
    final date = MaterialLocalizations.of(context).formatShortDate(item.sentAt);
    final time = TimeOfDay.fromDateTime(item.sentAt).format(context);
    return TapScale(
      onTap: () => openNotice(context, item.id),
      child: Panel(
        tint: item.read ? null : context.accent.withValues(alpha: .08),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: color.withValues(alpha: .15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(11),
                child: Icon(icon, color: color, size: 23),
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    item.body,
                    style: TextStyle(color: context.muted, height: 1.55),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '$date · $time',
                    style: TextStyle(color: context.muted, fontSize: 12),
                  ),
                  if (item.gameId != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        context.l.playNow,
                        style: TextStyle(
                          color: context.accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (!item.read)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 6, top: 6),
                child: CircleAvatar(radius: 4, backgroundColor: context.accent),
              ),
          ],
        ),
      ),
    );
  }
}
