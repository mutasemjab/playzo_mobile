import 'dart:async';

import 'package:flutter/services.dart';

import '../../domain/dial_country.dart';
import '../../ui/kit.dart';
import 'access_cubit.dart';
import 'account_bloc.dart';
import 'country_picker.dart';

Future<bool> requirePlayer(BuildContext context) async {
  final bloc = context.read<AccountBloc>();
  if (bloc.state.value != null) return true;
  await context.pushPage(const AccountForm());
  return bloc.state.value != null;
}

class AccountForm extends StatelessWidget {
  const AccountForm({this.edit, this.create = false, super.key});
  final Player? edit;
  final bool create;
  @override
  Widget build(BuildContext context) {
    if (edit case final Player player) return _EditAccount(player);
    return BlocProvider(
      create: (_) => AccessCubit(context.read<Accounts>(), create: create),
      child: const _AccessForm(),
    );
  }
}

class _AccessForm extends StatefulWidget {
  const _AccessForm();
  @override
  State<_AccessForm> createState() => _AccessFormState();
}

class _AccessFormState extends State<_AccessForm> {
  final name = TextEditingController(),
      email = TextEditingController(),
      phone = TextEditingController(),
      password = TextEditingController(),
      confirm = TextEditingController(),
      code = TextEditingController();
  final form = GlobalKey<FormState>();
  late DialCountry country = countryFor(
    WidgetsBinding.instance.platformDispatcher.locale.countryCode,
  );
  AccessCubit get access => context.read<AccessCubit>();

  @override
  void dispose() {
    for (final controller in [name, email, phone, password, confirm, code]) {
      controller.dispose();
    }
    super.dispose();
  }

  void show(AccessStep step) {
    FocusScope.of(context).unfocus();
    password.clear();
    confirm.clear();
    code.clear();
    access.switchTo(step);
  }

  void submit() {
    if (access.state.busy || !form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final number = latinDigits(phone.text.trim());
    switch (access.state.step) {
      case AccessStep.login:
        access.login(number, country.iso, password.text);
      case AccessStep.recover:
        access.request(email.text.trim(), VerificationPurpose.reset);
      case AccessStep.register:
      case AccessStep.verify:
        if (access.state.step == AccessStep.register && !access.verified) {
          access.request(email.text.trim(), VerificationPurpose.register);
        } else {
          access.confirm(
            code: latinDigits(code.text),
            name: name.text.trim(),
            phone: number,
            region: country.iso,
            password: password.text,
          );
        }
      case AccessStep.password:
        access.reset(password.text, number, country.iso);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return BlocListener<AccountBloc, AsyncState<Player>>(
      listenWhen: (a, b) => a.value == null && b.value != null && !b.busy,
      listener: (context, state) {
        TextInput.finishAutofillContext();
        Navigator.pop(context, true);
      },
      child: BlocConsumer<AccessCubit, AccessState>(
        listener: (context, state) {
          if (state.player case final Player user) {
            context.read<AccountBloc>().add(Authenticated(user));
          }
          if (state.changed ||
              (state.step == AccessStep.password &&
                  !state.busy &&
                  state.error == null)) {
            confirm.clear();
            password.clear();
            code.clear();
          }
          if (state.step == AccessStep.verify &&
              !state.busy &&
              state.error == null) {
            code.clear();
          }
        },
        builder: (context, state) {
          final step = state.step;
          final login = step == AccessStep.login,
              register = step == AccessStep.register,
              verify = step == AccessStep.verify,
              recover = step == AccessStep.recover,
              reset = step == AccessStep.password;
          final title = switch (step) {
            AccessStep.login => l.welcome,
            AccessStep.register => l.join,
            AccessStep.recover => l.recover,
            AccessStep.verify => l.enterCode,
            AccessStep.password => l.newPassword,
          };
          final hint = switch (step) {
            AccessStep.login => l.joinHint,
            AccessStep.register =>
              access.verified ? l.verifiedEmail : l.phoneSignup,
            AccessStep.recover => l.recoverHint,
            AccessStep.verify =>
              access.purpose == VerificationPurpose.reset
                  ? l.resetHint
                  : l.otpHint,
            AccessStep.password =>
              access.needsPhone ? l.linkPhone : l.verifiedEmail,
          };
          return PopScope(
            canPop: !state.busy,
            child: SurfacePage(
              '',
              AutofillGroup(
                child: Form(
                  key: form,
                  child: ListView(
                    key: ValueKey(step),
                    padding: const EdgeInsets.fromLTRB(23, 8, 23, 32),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    children: [
                      const Brand(size: 34),
                      const SizedBox(height: 26),
                      Entrance(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (verify || reset) ...[
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  color: context.accent.withValues(alpha: .15),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Icon(
                                    verify ? I.envelope : I.key,
                                    size: 29,
                                    color: context.accent,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                            ],
                            Text(title, style: context.heading(29)),
                            const SizedBox(height: 9),
                            Text(
                              hint,
                              style: TextStyle(
                                color: context.muted,
                                height: 1.6,
                              ),
                            ),
                            if (verify) ...[
                              const SizedBox(height: 5),
                              Text(
                                access.email,
                                textDirection: TextDirection.ltr,
                                style: TextStyle(
                                  color: context.accent,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                            if (state.changed)
                              Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: Text(
                                  l.passwordChanged,
                                  style: TextStyle(
                                    color: context.accent,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      AbsorbPointer(
                        absorbing: state.busy,
                        child: Column(
                          spacing: 14,
                          children: [
                            if (register) _NameField(name),
                            if (login ||
                                register ||
                                (reset && access.needsPhone))
                              PhoneField(
                                phone,
                                country,
                                (item) => setState(() => country = item),
                              ),
                            if (register || recover)
                              TextFormField(
                                key: const ValueKey('email'),
                                controller: email,
                                readOnly: access.verified,
                                autocorrect: false,
                                textDirection: TextDirection.ltr,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [AutofillHints.email],
                                decoration: InputDecoration(
                                  labelText: l.email,
                                  prefixIcon: const Icon(I.envelope),
                                ),
                                validator: (s) =>
                                    RegExp(
                                      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                                    ).hasMatch(s!.trim())
                                    ? null
                                    : l.invalidEmail,
                              ),
                            if (login || register || reset)
                              _PasswordField(
                                password,
                                label: reset ? l.newPassword : l.password,
                                login: login,
                                onSubmit: reset ? null : submit,
                              ),
                            if (reset)
                              _PasswordField(
                                confirm,
                                label: l.confirmPassword,
                                original: password,
                                onSubmit: submit,
                              ),
                            if (verify) ...[
                              TextFormField(
                                key: const ValueKey('otp'),
                                controller: code,
                                autofocus: true,
                                autofillHints: const [
                                  AutofillHints.oneTimeCode,
                                ],
                                textDirection: TextDirection.ltr,
                                textAlign: TextAlign.center,
                                keyboardType: TextInputType.number,
                                style: TextStyle(
                                  fontFamily: 'Outfit',
                                  fontWeight: FontWeight.w800,
                                  fontSize: 29,
                                  letterSpacing: access.digits == 4 ? 19 : 11,
                                ),
                                decoration: InputDecoration(
                                  hintText: '•' * access.digits,
                                  counterText: '',
                                  labelText: l.emailCode,
                                  floatingLabelBehavior:
                                      FloatingLabelBehavior.always,
                                ),
                                maxLength: access.digits,
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                    RegExp('[0-9٠-٩۰-۹]'),
                                  ),
                                ],
                                validator: (s) => s!.length == access.digits
                                    ? null
                                    : l.invalidCode,
                                onFieldSubmitted: (_) => submit(),
                              ),
                              Text(
                                l.otpLifetime,
                                style: TextStyle(
                                  color: context.muted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (login)
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: TextButton(
                            onPressed: state.busy
                                ? null
                                : () => show(AccessStep.recover),
                            child: Text(l.forgotPassword),
                          ),
                        ),
                      if (register || login)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            l.activityNotice,
                            style: TextStyle(
                              color: context.muted,
                              fontSize: 12,
                              height: 1.6,
                            ),
                          ),
                        )
                      else
                        const SizedBox(height: 18),
                      if (state.error != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            context.explain(state.error),
                            style: TextStyle(
                              color: context.colors.error,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ActionButton(
                        switch (step) {
                          AccessStep.login => l.signIn,
                          AccessStep.register =>
                            access.verified ? l.signUp : l.sendCode,
                          AccessStep.recover => l.sendCode,
                          AccessStep.verify => l.confirmCode,
                          AccessStep.password => l.changePassword,
                        },
                        submit,
                        busy: state.busy,
                      ),
                      if (verify) _Resend(access),
                      if (verify || register && access.verified)
                        TextButton(
                          onPressed: state.busy
                              ? null
                              : () => show(
                                  access.purpose == VerificationPurpose.register
                                      ? AccessStep.register
                                      : AccessStep.recover,
                                ),
                          child: Text(l.useOtherEmail),
                        ),
                      const SizedBox(height: 6),
                      TextButton(
                        onPressed: state.busy
                            ? null
                            : () => show(
                                login ? AccessStep.register : AccessStep.login,
                              ),
                        child: Text(login ? l.newHere : l.returning),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Resend extends StatefulWidget {
  const _Resend(this.access);
  final AccessCubit access;
  @override
  State<_Resend> createState() => _ResendState();
}

class _ResendState extends State<_Resend> {
  late final Timer timer;
  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final access = widget.access;
    final wait = access.wait;
    return TextButton(
      onPressed: wait > 0 || access.state.busy
          ? null
          : () => access.request(access.email, access.purpose),
      child: Text(wait > 0 ? '${context.l.resend}  ($wait)' : context.l.resend),
    );
  }
}

class _NameField extends StatelessWidget {
  const _NameField(this.name);
  final TextEditingController name;
  @override
  Widget build(BuildContext context) => TextFormField(
    controller: name,
    maxLength: 60,
    autofillHints: const [AutofillHints.name],
    textInputAction: TextInputAction.next,
    decoration: InputDecoration(
      labelText: context.l.name,
      counterText: '',
      prefixIcon: const Icon(I.user),
    ),
    validator: (s) => s!.trim().isEmpty ? context.l.requiredField : null,
  );
}

class _PasswordField extends StatefulWidget {
  const _PasswordField(
    this.controller, {
    required this.label,
    this.login = false,
    this.original,
    this.onSubmit,
  });
  final TextEditingController controller;
  final TextEditingController? original;
  final String label;
  final bool login;
  final VoidCallback? onSubmit;
  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool obscure = true;
  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return TextFormField(
      controller: widget.controller,
      textDirection: TextDirection.ltr,
      obscureText: obscure,
      enableSuggestions: false,
      autocorrect: false,
      textInputAction: widget.onSubmit == null
          ? TextInputAction.next
          : TextInputAction.done,
      onFieldSubmitted: (_) => widget.onSubmit?.call(),
      autofillHints: [
        widget.login ? AutofillHints.password : AutofillHints.newPassword,
      ],
      decoration: InputDecoration(
        labelText: widget.label,
        prefixIcon: const Icon(I.lockKey),
        suffixIcon: IconButton(
          onPressed: () => setState(() => obscure = !obscure),
          icon: Icon(obscure ? I.eye : I.eyeSlash),
        ),
      ),
      validator: (s) {
        if (s!.length < (widget.login ? 1 : 8) || s.length > 72) {
          return l.invalidPassword;
        }
        if (widget.original != null && s != widget.original!.text) {
          return l.wrongConfirm;
        }
        return null;
      },
    );
  }
}

class _EditAccount extends StatefulWidget {
  const _EditAccount(this.player);
  final Player player;
  @override
  State<_EditAccount> createState() => _EditAccountState();
}

class _EditAccountState extends State<_EditAccount> {
  final form = GlobalKey<FormState>();
  late final name = TextEditingController(text: widget.player.name);
  late String title = widget.player.title ?? '';
  late String? iso = widget.player.country;
  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return SurfacePage(
      l.editProfile,
      BlocConsumer<AccountBloc, AsyncState<Player>>(
        listenWhen: (before, after) => before.busy && !after.busy,
        listener: (context, state) {
          if (state.problem == null) {
            Navigator.pop(context);
          } else {
            context.notify(context.explain(state.problem));
          }
        },
        builder: (context, state) => Form(
          key: form,
          child: ListView(
            padding: const EdgeInsets.all(22),
            children: [
              _NameField(name),
              const SizedBox(height: 18),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(I.globeHemisphereWest),
                title: Text(
                  iso == null ? l.country : countryFor(iso).name(context.ar),
                ),
                trailing: const Icon(P.caretDown),
                onTap: () async {
                  final result = await selectCountry(context, countryFor(iso));
                  if (mounted && result != null) {
                    setState(() => iso = result.iso);
                  }
                },
              ),
              if (widget.player.titles.isNotEmpty)
                DropdownButtonFormField<String>(
                  initialValue: title,
                  decoration: InputDecoration(labelText: l.title),
                  items: [
                    DropdownMenuItem(value: '', child: Text(l.noTitle)),
                    for (final t in widget.player.titles)
                      DropdownMenuItem(value: t, child: Text(t)),
                  ],
                  onChanged: (next) => setState(() => title = next ?? ''),
                ),
              const SizedBox(height: 24),
              ActionButton(l.save, () {
                if (form.currentState!.validate()) {
                  context.read<AccountBloc>().add(
                    EditPlayer(
                      name: name.text.trim(),
                      country: iso,
                      title: title,
                    ),
                  );
                }
              }, busy: state.busy),
            ],
          ),
        ),
      ),
    );
  }
}

class PreferencesPage extends StatefulWidget {
  const PreferencesPage(this.player, {super.key});
  final Player player;
  @override
  State<PreferencesPage> createState() => _PreferencesPageState();
}

class _PreferencesPageState extends State<PreferencesPage> {
  late final selected = {...widget.player.interests};
  @override
  Widget build(BuildContext context) {
    final list = context.read<LoadCubit<List<Category>>>();
    return SurfacePage(
      context.l.interests,
      BlocConsumer<AccountBloc, AsyncState<Player>>(
        listenWhen: (a, b) => a.busy && !b.busy,
        listener: (context, state) {
          if (state.problem == null) {
            Navigator.pop(context);
          } else {
            context.notify(context.explain(state.problem));
          }
        },
        builder: (context, state) => AsyncBody(
          list,
          () => list.run(context.read<Catalog>().categories),
          (categories) => ListView(
            padding: const EdgeInsets.all(22),
            children: [
              Text(
                context.l.interestHint,
                style: TextStyle(color: context.muted, height: 1.6),
              ),
              const SizedBox(height: 22),
              Wrap(
                spacing: 10,
                runSpacing: 12,
                children: [
                  for (final item in categories)
                    Pill(
                      item.label(context.lang),
                      icon: selected.contains(item.id) ? P.check : P.plus,
                      filled: selected.contains(item.id),
                      onTap: () => setState(() {
                        if (!selected.add(item.id)) selected.remove(item.id);
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 35),
              ActionButton(
                context.l.save,
                () => context.read<AccountBloc>().add(
                  EditPlayer(interests: selected),
                ),
                busy: state.busy,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
