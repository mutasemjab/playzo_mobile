import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playzo/data/packaged_catalog.dart';
import 'package:playzo/domain/models.dart';
import 'package:playzo/ui/art.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final catalog = PackagedCatalog(
    Uri.parse('https://playzo.mutasemjaber.online/api/v1'),
  );

  test(
    'Preview pagination contains 77 distinct cards with bundled artwork',
    () async {
      final seen = <int>[];
      final external = <Uri>{};
      while (true) {
        final batch = await catalog.list(originalsOnly: false, exclude: seen);
        for (final game in batch.items) {
          expect(game.localPreview, isTrue);
          expect(seen, isNot(contains(game.id)));
          seen.add(game.id);
          if (game.external) external.add(game.url);
          expect(
            await rootBundle.loadString(game.localCover!),
            contains('<svg'),
          );
        }
        if (!batch.more) break;
      }
      expect(seen, hasLength(77));
      expect(external, hasLength(50));
      expect((await catalog.details(-1)).game.original, 'quiz');
    },
  );

  test('Originals are self-contained in both languages', () async {
    final batch = await catalog.list(originalsOnly: true);
    final second = await catalog.list(originalsOnly: true, page: 2);
    final items = [...batch.items, ...second.items];
    expect(items, hasLength(27));
    for (final game in items) {
      for (final arabic in [true, false]) {
        final doc = await Originals.document(game.original!, arabic: arabic);
        expect(doc, contains('lang="${arabic ? 'ar' : 'en'}"'));
        expect(doc, contains('data-game="${game.original}"'));
        expect(doc, isNot(contains('__ASSETS__')));
        expect(doc, isNot(contains('<script src=')));
        expect(doc, contains('playzo:init'));
      }
    }
    await expectLater(
      Originals.document('invalid', arabic: true),
      throwsA(Problem.unsupported),
    );
  });
}
