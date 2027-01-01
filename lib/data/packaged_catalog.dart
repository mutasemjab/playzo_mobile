import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/models.dart';

/// Preview records have negative IDs. They never call authenticated game endpoints.
class PackagedCatalog {
  PackagedCatalog(this.base);
  final Uri base;
  static const _categories = {
    'racing': Category(1, 'Racing', 'سباقات'),
    'puzzle': Category(2, 'Puzzle', 'ذكاء'),
    'physics': Category(3, 'Physics', 'فيزياء وتدمير'),
    'arcade': Category(4, 'Arcade', 'أركيد'),
    'sports': Category(5, 'Sports', 'رياضة'),
    'strategy': Category(6, 'Strategy', 'استراتيجية'),
    'trivia': Category(7, 'Trivia', 'ثقافة عامة'),
    'numbers': Category(8, 'Numbers', 'حساب ومنطق'),
    'memory': Category(9, 'Memory & focus', 'ذاكرة وتركيز'),
  };

  Future<List<Game>> _games(bool originalsOnly) async {
    final originals =
        jsonDecode(await rootBundle.loadString('assets/originals/games.json'))
            as Map;
    final games = <Game>[];
    for (final entry in originals.entries) {
      final item = entry.value;
      games.add(
        Game(
          id: -games.length - 1,
          name: item['name'],
          description: item['description'],
          original: entry.key,
          category: _categories[item['category']]!,
          url: base.resolve('/originals/${entry.key}'),
          target: 60,
          max: 150,
        ),
      );
    }
    if (!originalsOnly) {
      final embeds =
          jsonDecode(await rootBundle.loadString('assets/library/embeds.json'))
              as List;
      for (final item in embeds) {
        games.add(
          Game(
            id: -games.length - 1,
            name: item['name'],
            description: 'Mentogames',
            category: _categories[item['category']]!,
            url: Uri.parse(item['url']),
          ),
        );
      }
    }
    return games;
  }

  Future<Batch<Game>> list({
    required bool originalsOnly,
    int page = 1,
    int? category,
    String? search,
    List<int> exclude = const [],
    Set<int>? seen,
  }) async {
    const limit = 16;
    final query = search?.trim().toLowerCase() ?? '';
    var games = await _games(originalsOnly);
    if (seen != null) {
      games.shuffle();
      games = [
        ...games.where((g) => !seen.contains(g.id)),
        ...games.where((g) => seen.contains(g.id)),
      ];
    }
    final items = games
        .where(
          (g) =>
              !exclude.contains(g.id) &&
              (category == null || category == g.category.id),
        )
        .where(
          (g) =>
              g.name.toLowerCase().contains(query) ||
              (Originals.labels[g.original]?.contains(query) ?? false),
        )
        .skip((page - 1) * limit)
        .take(limit + 1)
        .toList();
    return Batch(items.take(limit).toList(), items.length > limit);
  }

  Future<GamePage> details(int id) async {
    final items = await _games(false);
    final game = items.firstWhere(
      (g) => g.id == id,
      orElse: () => throw Problem.missing,
    );
    return GamePage(
      game,
      items
          .where((g) => g.id != id && g.category.id == game.category.id)
          .take(6)
          .toList(),
      const [],
    );
  }
}

class Originals {
  static const labels = {
    'quiz': "شرارة المعرفة",
    'logic': "صح أو خدعة",
    'math': "سباق الحساب",
    'pattern': "الرقم الناقص",
    'memory': "صدى الذاكرة",
    'odd': "عين الصقر",
    'ink': "خدعة الألوان",
    'twins': "توأم النجوم",
    'maze': "متاهة الكنز",
    'glow': "أطفئ الأنوار",
    'wire': "وصلة كهرباء",
    'basket': "المبلغ بالضبط",
    'order': "رتّب بسرعة",
    'pulse': "نقطة التوقيت",
    'lanes': "مناورة",
    'spark': "صيّاد الوميض",
    'mirror': "تحدّي المرآة",
    'trail': "أثر الضوء",
    'reflex': "إشارة الانطلاق",
    'catcher': "مطر الجواهر",
    'slide': "المربعات المنزلقة",
    'vault': "خزنة الألوان",
    'slices': "مبارزة الكسور",
    'balance': "ميزان السماء",
    'shapes': "عاصفة الأشكال",
    'cups': "أين لونا؟",
    'words': "رتّب الحروف",
  };

  static Future<String> document(String slug, String lang) async {
    if (!labels.containsKey(slug)) throw Problem.unsupported;
    // Arabic and English are written inside the games themselves.
    final words = !const {'ar', 'en'}.contains(lang);
    final scripts = [
      if (words) 'words/$lang.js',
      'questions.js',
      'workshop.js',
      'arcade.js',
      'game.js',
    ];
    final parts = await Future.wait([
      for (final file in ['game.html', 'game.css', ...scripts])
        rootBundle.loadString('assets/originals/$file'),
    ]);
    var html = parts[0]
        .replaceFirst(
          '<script src="__ASSETS__/words/__LANG__.js"></script>',
          words ? '<script src="__ASSETS__/words/$lang.js"></script>' : '',
        )
        .replaceAll('__LANG__', lang)
        .replaceAll('__GAME__', slug)
        .replaceFirst(
          '<link rel="stylesheet" href="__ASSETS__/game.css">',
          '<style>${parts[1]}</style>',
        );
    for (var i = 0; i < scripts.length; i++) {
      html = html.replaceFirst(
        '<script src="__ASSETS__/${scripts[i]}"></script>',
        '<script>${parts[i + 2]}</script>',
      );
    }
    return html;
  }
}
