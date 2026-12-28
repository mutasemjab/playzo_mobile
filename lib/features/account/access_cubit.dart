import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/async_state.dart';
import '../../domain/models.dart';
import '../../domain/repositories.dart';

enum AccessStep { login, register, recover, verify, password }

class AccessState {
  const AccessState(
    this.step, {
    this.busy = false,
    this.error,
    this.player,
    this.changed = false,
  });
  final AccessStep step;
  final bool busy, changed;
  final Player? player;
  final Problem? error;
}

class AccessCubit extends Cubit<AccessState> {
  AccessCubit(this.accounts, {bool create = false})
    : super(AccessState(create ? AccessStep.register : AccessStep.login));
  final Accounts accounts;
  VerificationPurpose purpose = VerificationPurpose.register;
  String email = '';
  MailProof? _proof;
  bool get needsPhone => _proof?.needsPhone ?? false;
  bool get verified => _proof != null;
  int digits = 6;
  DateTime _retry = DateTime.now();
  int get wait => ((_retry.difference(DateTime.now()).inMilliseconds) / 1000)
      .ceil()
      .clamp(0, 3600);

  void switchTo(AccessStep step) {
    if (state.busy) return;
    _proof = null;
    emit(AccessState(step));
  }

  Future<void> _run(Future<AccessState> Function() action) async {
    if (state.busy || isClosed) return;
    final step = state.step;
    emit(AccessState(step, busy: true));
    try {
      final next = await action();
      if (!isClosed) emit(next);
    } catch (e) {
      if (isClosed) return;
      var target = step;
      if (e == Problem.verificationExpired) {
        _proof = null;
        target = purpose == VerificationPurpose.register
            ? AccessStep.register
            : AccessStep.recover;
      } else if (verified && purpose == VerificationPurpose.register) {
        target = AccessStep.register;
      }
      emit(AccessState(target, error: problemOf(e)));
    }
  }

  Future<void> login(String phone, String region, String password) => _run(
    () async => AccessState(
      AccessStep.login,
      player: await accounts.signIn(phone, password, region: region),
    ),
  );

  Future<void> request(String address, VerificationPurpose forPurpose) =>
      _run(() async {
        final challenge = await accounts.sendCode(address, forPurpose);
        _proof = null;
        email = address;
        purpose = forPurpose;
        digits = challenge.digits;
        _retry = DateTime.now().add(Duration(seconds: challenge.retryAfter));
        return const AccessState(AccessStep.verify);
      });

  Future<void> confirm({
    required String code,
    required String name,
    required String phone,
    required String region,
    required String password,
  }) => _run(() async {
    _proof ??= await accounts.verify(email, purpose, code);
    if (purpose == VerificationPurpose.reset) {
      return const AccessState(AccessStep.password);
    }
    final user = await accounts.register(
      name: name,
      email: email,
      phone: phone,
      region: region,
      password: password,
      ticket: _proof!.ticket,
    );
    return AccessState(AccessStep.register, player: user);
  });

  Future<void> reset(String password, String phone, String region) =>
      _run(() async {
        await accounts.resetPassword(
          email: email,
          password: password,
          ticket: _proof!.ticket,
          phone: needsPhone ? phone : null,
          region: needsPhone ? region : null,
        );
        _proof = null;
        return const AccessState(AccessStep.login, changed: true);
      });
}
