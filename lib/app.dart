import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart' show kIsWeb, setEquals;
import 'package:flutter/services.dart';

import 'core/environment.dart';
import 'domain/peer_link.dart';
import 'features/account/account_bloc.dart';
import 'features/notifications/inbox.dart';
import 'features/account/profile.dart';
import 'features/arena/arena.dart';
import 'features/catalog/catalog_bloc.dart';
import 'features/catalog/feed.dart';
import 'features/catalog/explore.dart';
import 'features/live/host_cubit.dart';
import 'features/play/play_bloc.dart';
import 'features/play/player.dart';
import 'features/settings/settings_cubit.dart';
import 'l10n/strings.dart';
import 'ui/kit.dart';

class InvalidConfig extends StatelessWidget {
  const InvalidConfig({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    localizationsDelegates: Strings.localizationsDelegates,
    supportedLocales: Strings.supportedLocales,
    home: Builder(
      builder: (context) =>
          Scaffold(body: Zero(context.l.unavailable, icon: P.warningCircle)),
    ),
  );
}

class PlayzoApp extends StatelessWidget {
  const PlayzoApp({super.key});
  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (_) => RoundQueue(),
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) =>
                AccountBloc(context.read<Accounts>())..add(Restore()),
          ),
          BlocProvider(
            create: (context) =>
                LoadCubit<List<Category>>()
                  ..run(context.read<Catalog>().categories),
          ),
          BlocProvider(
            create: (context) =>
                CatalogBloc(context.read<Catalog>())..add(Browse()),
          ),
          BlocProvider(
            create: (context) =>
                HostCubit(context.read<Live>(), context.read<LinkFactory>()),
          ),
        ],
        child: BlocBuilder<SettingsCubit, Settings>(
          builder: (context, state) {
            return MaterialApp(
              title: 'Playzo',
              debugShowCheckedModeBanner: false,
              theme: playTheme(
                dark: false,
                ar: const {'ar', 'ur'}.contains(state.lang),
              ),
              darkTheme: playTheme(
                dark: true,
                ar: const {'ar', 'ur'}.contains(state.lang),
              ),
              themeMode: state.dark ? ThemeMode.dark : ThemeMode.light,
              locale: Locale(state.lang),
              supportedLocales: Strings.supportedLocales,
              localizationsDelegates: Strings.localizationsDelegates,
              themeAnimationDuration: const Duration(milliseconds: 330),
              themeAnimationCurve: Curves.easeOutCubic,
              home: const NoticeHost(_Start()),
            );
          },
        ),
      ),
    );
  }
}

class _Start extends StatefulWidget {
  const _Start();
  @override
  State<_Start> createState() => _StartState();
}

class _StartState extends State<_Start> {
  StreamSubscription<Uri>? links;
  String? waiting;
  bool restoring = true;
  late final AppLifecycleListener lifecycle;
  DateTime? hidden;
  @override
  void initState() {
    super.initState();
    lifecycle = AppLifecycleListener(
      onShow: reconnect,
      onHide: () => hidden = DateTime.now(),
    );
    if (!kIsWeb) {
      links = AppLinks().uriLinkStream.listen((uri) {
        if (mounted) invite(context.read<Environment>().inviteCode(uri));
      }, onError: (Object _) {});
    } else {
      waiting = Uri.base.queryParameters['invite'];
    }
  }

  // The app may have opened without a connection, for example on a plane.
  void reconnect() {
    final account = context.read<AccountBloc>().state;
    final feed = context.read<CatalogBloc>();
    if (account.value == null && account.problem == Problem.offline) {
      context.read<AccountBloc>().add(Restore());
    }
    final away = DateTime.now().difference(hidden ?? DateTime.now());
    if (away.inMinutes >= 30 ||
        (feed.state.games.firstOrNull?.localPreview ?? false)) {
      feed.add(Browse(feed.state.query));
    }
  }

  void invite(String? code) async {
    if (code == null || !mounted) return;
    if (restoring) {
      waiting = code;
      return;
    }
    waiting = null;
    try {
      final data = await context.read<Catalog>().invite(code);
      if (!mounted) return;
      Navigator.of(context).popUntil((r) => r.isFirst);
      if (data.expired) context.notify(context.l.expiredInvite);
      await launchGame(
        context,
        data.game,
        challenge: data.challenge,
        code: data.code,
      );
    } catch (e) {
      if (mounted) context.notify(context.explain(problemOf(e)));
    }
  }

  @override
  void dispose() {
    links?.cancel();
    lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<AccountBloc, AsyncState<Player>>(
    listener: (context, state) {
      if (restoring && !state.busy) {
        restoring = false;
        WidgetsBinding.instance.addPostFrameCallback((_) => invite(waiting));
      }
      if (state.problem == Problem.expired) context.notify(context.l.expired);
      if (!state.busy && state.value == null) {
        context.read<HostCubit>().remove();
      }
    },
    buildWhen: (before, next) {
      final changed =
          before.value?.id != next.value?.id ||
          !setEquals(before.value?.interests, next.value?.interests);
      if (changed && !next.busy && !restoring) {
        context.read<CatalogBloc>().add(Browse());
      }
      return !next.busy;
    },
    builder: (context, state) {
      if (restoring && state.busy) {
        return const Scaffold(
          body: Center(child: Entrance(child: Brand(size: 42))),
        );
      }
      return const Shell();
    },
  );
}

class TabsCubit extends Cubit<int> {
  TabsCubit() : super(0);
  void change(int value) => emit(value);
}

class Shell extends StatelessWidget {
  const Shell({super.key});
  @override
  Widget build(BuildContext context) =>
      BlocProvider(create: (_) => TabsCubit(), child: const _MainTabs());
}

class _MainTabs extends StatefulWidget {
  const _MainTabs();
  @override
  State<_MainTabs> createState() => _MainTabsState();
}

class _MainTabsState extends State<_MainTabs> {
  final seen = {0};
  @override
  Widget build(BuildContext context) {
    final index = context.watch<TabsCubit>().state;
    seen.add(index);
    final l = context.l;
    final items = [
      (I.gameController, F.gameController, l.play),
      (I.compass, F.compass, l.discover),
      (I.trophy, F.trophy, l.arena),
      (I.userCircle, F.userCircle, l.profile),
    ];
    final wide = MediaQuery.sizeOf(context).width >= 1030;
    final tabs = <Widget>[
      const Feed(),
      BlocProvider(
        key: ValueKey(
          context.select((AccountBloc bloc) => bloc.state.value?.id),
        ),
        create: (ctx) =>
            CatalogBloc.linked(ctx.read<CatalogBloc>())..add(Browse()),
        child: const Explore(),
      ),
      const ArenaPage(),
      const ProfilePage(),
    ];
    final body = IndexedStack(
      index: index,
      sizing: StackFit.expand,
      children: [
        for (var i = 0; i < tabs.length; i++)
          if (seen.contains(i))
            TickerMode(
              enabled: index == i,
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: i == 0 ? (wide ? 870 : 510) : 760,
                  ),
                  child: tabs[i],
                ),
              ),
            )
          else
            const SizedBox.shrink(),
      ],
    );
    Widget item(int i) {
      final active = index == i;
      final data = items[i];
      final color = active ? context.accent : context.muted;
      final text = Text(
        data.$3,
        maxLines: 1,
        style: TextStyle(
          color: color,
          fontSize: wide
              ? 16
              : context.ar
              ? 11
              : 12,
          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
        ),
      );
      final icon = AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        transitionBuilder: (c, a) => ScaleTransition(
          scale: CurvedAnimation(parent: a, curve: Curves.easeOutBack),
          child: c,
        ),
        child: Icon(
          active ? data.$2 : data.$1,
          key: ValueKey(active),
          color: color,
          size: 26,
        ),
      );
      return Semantics(
        selected: active,
        child: TapScale(
          onTap: () {
            if (i != index) {
              if (!kIsWeb) HapticFeedback.selectionClick();
              context.read<TabsCubit>().change(i);
            } else if (i == 0) {
              // Tapping Play again brings new games.
              context.read<CatalogBloc>().add(Browse());
            }
          },
          child: wide
              ? AnimatedContainer(
                  duration: const Duration(milliseconds: 230),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(17),
                    color: active
                        ? color.withValues(alpha: .1)
                        : Colors.transparent,
                  ),
                  child: Row(
                    children: [
                      icon,
                      const SizedBox(width: 14),
                      Flexible(
                        child: FittedBox(fit: BoxFit.scaleDown, child: text),
                      ),
                    ],
                  ),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      height: 33,
                      width: 54,
                      decoration: BoxDecoration(
                        color: active
                            ? context.accent.withValues(alpha: .12)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: icon,
                    ),
                    const SizedBox(height: 4),
                    FittedBox(fit: BoxFit.scaleDown, child: text),
                  ],
                ),
        ),
      );
    }

    final sidebar = SizedBox(
      width: 205,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 22),
            const Brand(size: 34),
            const SizedBox(height: 46),
            for (var i = 0; i < 4; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: item(i),
              ),
          ],
        ),
      ),
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: context.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: SafeArea(
          child: wide
              ? Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 1210,
                      maxHeight: 1030,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: Row(
                        children: [
                          sidebar,
                          const SizedBox(width: 34),
                          Expanded(child: body),
                        ],
                      ),
                    ),
                  ),
                )
              : body,
        ),
        bottomNavigationBar: wide
            ? null
            : DecoratedBox(
                decoration: BoxDecoration(
                  color: context.colors.surface,
                  border: Border(top: BorderSide(color: context.line)),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 9,
                    ),
                    child: Row(
                      children: [
                        for (var i = 0; i < 4; i++) Expanded(child: item(i)),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
