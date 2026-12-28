import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:playzo/data/countries.dart';
import 'package:playzo/domain/dial_country.dart';
import 'package:playzo/domain/models.dart';
import 'package:playzo/features/account/access_cubit.dart';

import 'fixtures.dart';

void main() {
  const email = 'test@example.org';
  const phone = '0791234567';
  const password = 'temporary-password';
  late TestAccounts repo;
  late AccessCubit access;
  setUp(() {
    repo = TestAccounts();
    access = AccessCubit(repo);
  });
  tearDown(() => access.close());

  test(
    'All calling regions are selectable by code, Arabic and English names',
    () {
      expect(countries.map((c) => c.iso).toSet(), hasLength(245));
      for (final term in ['jordan', 'JO', 'الأردن', 'الاردن', '٩٦٢', '+962']) {
        expect(
          countries.where((c) => c.matches(term)).map((c) => c.iso),
          contains('JO'),
        );
      }
      expect(latinDigits('٠٧٩۱۲۳'), '079123');
      expect(countries.firstWhere((c) => c.iso == 'PS').prefix, '+970');
      expect(countries.where((c) => c.prefix == '+1').length, greaterThan(1));
    },
  );

  test(
    'No account until confirmation and rejected code remains retryable',
    () async {
      const purpose = VerificationPurpose.register;
      when(() => repo.sendCode(email, purpose))
          .thenAnswer((_) async => (digits: 4, retryAfter: 60));
      when(() => repo.verify(email, purpose, '2222'))
          .thenThrow(Problem.invalidCode);
      when(() => repo.verify(email, purpose, '1111'))
          .thenAnswer((_) async => (ticket: 't', needsPhone: false));
      when(
        () => repo.register(
          name: 'Luna',
          email: email,
          password: password,
          phone: phone,
          region: 'JO',
          ticket: 't',
        ),
      ).thenAnswer((_) async => player);
      access.switchTo(AccessStep.register);
      await access.request(email, purpose);
      expect(access.state.step, AccessStep.verify);
      expect(access.wait, greaterThan(0));
      Future<void> confirm(String code) => access.confirm(
        code: code,
        name: 'Luna',
        phone: phone,
        region: 'JO',
        password: password,
      );
      await confirm('2222');
      expect(access.state.error, Problem.invalidCode);
      expect(access.state.player, isNull);
      await confirm('1111');
      expect(access.state.player, player);
    },
  );

  test('A legacy player sets a phone only on verified recovery', () async {
    const purpose = VerificationPurpose.reset;
    when(() => repo.sendCode(email, purpose))
        .thenAnswer((_) async => (digits: 6, retryAfter: 60));
    when(() => repo.verify(email, purpose, '654321'))
        .thenAnswer((_) async => (ticket: 't', needsPhone: true));
    when(
      () => repo.resetPassword(
        email: email,
        password: password,
        ticket: 't',
        phone: phone,
        region: 'JO',
      ),
    ).thenAnswer((_) async {});
    await access.request(email, purpose);
    expect(access.digits, 6);
    await access.confirm(
      code: '654321',
      name: '',
      phone: '',
      region: 'JO',
      password: '',
    );
    expect(access.state.step, AccessStep.password);
    expect(access.needsPhone, isTrue);
    await access.reset(password, phone, 'JO');
    expect(access.state.changed, isTrue);
    expect(access.state.step, AccessStep.login);
    expect(access.verified, isFalse);
  });
}
