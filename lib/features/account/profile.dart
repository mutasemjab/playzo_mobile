import '../../ui/kit.dart';
import '../settings/settings_cubit.dart';
import '../studio/studio.dart';
import '../notifications/inbox.dart';
import '../notifications/notice_cubit.dart';
import '../catalog/explore.dart';
import '../live/live_page.dart';
import 'account_bloc.dart';
import 'auth.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final player = context.select((AccountBloc b) => b.state.value);
    return ListView(
      padding: const EdgeInsets.fromLTRB(19, 10, 19, 26),
      children: [
        Row(
          children: [
            Expanded(child: Text(l.profile, style: context.heading(29))),
            if (player != null)
              RoundButton(
                P.pencilSimple,
                l.editProfile,
                () => context.pushPage(AccountForm(edit: player)),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Entrance(child: player == null ? const _Guest() : _PlayerCard(player)),
        const SizedBox(height: 16),
        if (player != null) ...[
          Stats([
            (F.lightning, '${player.xp}', l.xp),
            (F.coins, '${player.coins}', l.coins),
            (F.fire, '${player.streak}', l.streak),
          ]),
          if (player.dailyOriginals case final int count) ...[
            SectionTitle(l.dailyQuest),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        count == 3 ? F.trophy : F.lightning,
                        color: context.accent,
                      ),
                      const SizedBox(width: 10),
                      for (int i = 0; i < 3; i++)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 450),
                              height: 9,
                              decoration: BoxDecoration(
                                color: i < count
                                    ? context.accent
                                    : context.muted.withValues(alpha: .22),
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(width: 10),
                      Text(
                        '$count / 3',
                        textDirection: TextDirection.ltr,
                        style: context.heading(16),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    count >= 3 ? l.questDone : l.questGoal,
                    style: const TextStyle(height: 1.6),
                  ),
                ],
              ),
            ),
          ],
          SectionTitle(l.achievements),
          if (player.titles.isEmpty)
            Text(
              l.exploreToEarn,
              style: TextStyle(color: context.muted, height: 1.6),
            )
          else
            Wrap(
              spacing: 9,
              runSpacing: 8,
              children: [
                for (final t in player.titles)
                  Pill(
                    t,
                    icon: F.medal,
                    accent: context.dark ? Palette.gold : context.accent,
                  ),
              ],
            ),
          const SizedBox(height: 19),
          Panel(
            padding: 3,
            child: Column(
              children: [
                _tile(
                  context,
                  I.bookmarkSimple,
                  l.favorites,
                  () => context.pushPage(const LibraryPage()),
                ),
                if (player.dailyOriginals != null)
                  _tile(
                    context,
                    F.timer,
                    l.recent,
                    () => context.pushPage(const LibraryPage(recent: true)),
                  ),
                _tile(
                  context,
                  I.slidersHorizontal,
                  l.interests,
                  () => context.pushPage(PreferencesPage(player)),
                ),
                _tile(
                  context,
                  I.code,
                  l.studio,
                  () => context.pushPage(const StudioPage()),
                ),
              ],
            ),
          ),
        ],
        SectionTitle(l.settings),
        Panel(
          padding: 3,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(I.translate),
                title: Text(l.language),
                trailing: Pill(SettingsCubit.languages[context.lang]!),
                onTap: () => _pickLanguage(context),
              ),
              if (player != null && context.read<NoticeCubit?>() != null)
                _tile(
                  context,
                  Icons.notifications_none_rounded,
                  l.notices,
                  () => context.pushPage(const Inbox()),
                ),
              SwitchListTile(
                secondary: Icon(context.dark ? I.moonStars : I.sun),
                title: Text(l.darkMode),
                value: context.dark,
                onChanged: context.read<SettingsCubit>().theme,
              ),
              if (player != null) const WatchSwitch(),
              _tile(
                context,
                I.shieldCheck,
                l.privacy,
                () => showModalBottomSheet<void>(
                  context: context,
                  builder: (context) => SafeArea(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.privacy, style: context.heading()),
                          const SizedBox(height: 14),
                          Text(
                            l.privacyBody,
                            style: const TextStyle(height: 1.7),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l.livePrivacy,
                            style: const TextStyle(height: 1.7),
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            child: Text(l.licenses),
                            onPressed: () => showLicensePage(
                              context: context,
                              applicationName: 'Playzo',
                              applicationVersion: '1.3.0',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (player != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: TextButton.icon(
              onPressed: () => context.read<AccountBloc>().add(SignOut()),
              style: TextButton.styleFrom(
                foregroundColor: context.colors.error,
              ),
              icon: const Icon(P.signOut),
              label: Text(l.signOut),
            ),
          ),
      ],
    );
  }

  Widget _tile(
    BuildContext context,
    IconData icon,
    String title,
    VoidCallback tap,
  ) => ListTile(
    leading: Icon(icon),
    title: Text(title),
    onTap: tap,
    trailing: Icon(
      context.rtl ? I.caretLeft : I.caretRight,
      color: context.muted,
      size: 20,
    ),
  );
}

Future<void> _pickLanguage(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  builder: (sheet) => SafeArea(
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(sheet).height * .7,
      ),
      child: ListView(
        shrinkWrap: true,
        children: [
          for (final MapEntry(key: code, value: name)
              in SettingsCubit.languages.entries)
            ListTile(
              title: Text(name),
              selected: code == context.lang,
              trailing: code == context.lang ? const Icon(P.check) : null,
              onTap: () {
                Navigator.pop(sheet);
                context.read<SettingsCubit>().language(code);
              },
            ),
        ],
      ),
    ),
  ),
);

class _Guest extends StatelessWidget {
  const _Guest();
  @override
  Widget build(BuildContext context) => Panel(
    padding: 22,
    child: Column(
      children: [
        const Brand(size: 31),
        const SizedBox(height: 22),
        const ClipOval(
          child: Image(
            image: AssetImage('assets/art/orbit.png'),
            width: 104,
            height: 104,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),
        ),
        const SizedBox(height: 14),
        Text(context.l.join, style: context.heading(24)),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Text(
            context.l.joinHint,
            textAlign: TextAlign.center,
            style: TextStyle(height: 1.6, color: context.muted),
          ),
        ),
        ActionButton(
          context.l.signUp,
          () => context.pushPage(const AccountForm(create: true)),
        ),
        TextButton(
          onPressed: () => context.pushPage(const AccountForm()),
          child: Text(context.l.signIn),
        ),
      ],
    ),
  );
}

class _PlayerCard extends StatelessWidget {
  const _PlayerCard(this.player);
  final Player player;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(26),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xff8052ec), Color(0xff4825a2)],
      ),
    ),
    padding: const EdgeInsets.all(20),
    child: DefaultTextStyle.merge(
      style: const TextStyle(color: Colors.white),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: Palette.lime,
                foregroundColor: Palette.ink,
                child: Text(
                  player.name.characters.first.toUpperCase(),
                  style: context.heading(),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      player.name,
                      style: context.heading(22),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (player.phone case final String phone)
                      Text(
                        phone,
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    Text(
                      player.title ?? player.email,
                      style: const TextStyle(color: Colors.white70),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Text(
                '${context.l.level} ${player.level}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Text(
                '${100 - player.nextLevel} / 100 XP',
                textDirection: TextDirection.ltr,
              ),
            ],
          ),
          const SizedBox(height: 10),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1 - player.nextLevel / 100),
            duration: const Duration(milliseconds: 750),
            curve: Curves.easeOutCubic,
            builder: (_, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 9,
              borderRadius: BorderRadius.circular(8),
              backgroundColor: Colors.white24,
              color: Palette.lime,
            ),
          ),
        ],
      ),
    ),
  );
}
