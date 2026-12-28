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
    final originals = jsonDecode(
      await rootBundle.loadString('assets/originals/games.json'),
    ) as Map;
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
      final embeds = jsonDecode(
        await rootBundle.loadString('assets/library/embeds.json'),
      ) as List;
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
  }) async {
    const limit = 16;
    final query = search?.trim().toLowerCase() ?? '';
    final items = (await _games(originalsOnly))
        .where(
          (g) =>
              !exclude.contains(g.id) &&
              (category == null || category == g.category.id),
        )
        .where(
          (g) =>
              g.name.toLowerCase().contains(query) ||
              (Originals.labels[g.original]?.ar.contains(query) ?? false),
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
    'quiz': (
      ar: "شرارة المعرفة",
      hint: "Pick the answer and discover a fact after every question.",
    ),
    'logic': (
      ar: "صح أو خدعة",
      hint: "Fact or fiction? Test your instincts and learn why.",
    ),
    'math': (
      ar: "سباق الحساب",
      hint: "Solve arithmetic puzzles that grow with your skill.",
    ),
    'pattern': (
      ar: "الرقم الناقص",
      hint: "Spot the hidden rule and complete the sequence.",
    ),
    'memory': (
      ar: "صدى الذاكرة",
      hint: "Watch the lights and repeat their sequence.",
    ),
    'odd': (
      ar: "عين الصقر",
      hint: "Find the odd shape as the grid gets trickier.",
    ),
    'ink': (
      ar: "خدعة الألوان",
      hint: "Match the ink color and ignore the meaning of the word.",
    ),
    'twins': (
      ar: "توأم النجوم",
      hint: "Turn over the tiles and match pairs before you run out of turns.",
    ),
    'maze': (
      ar: "متاهة الكنز",
      hint: "Step through the maze and reach the diamond.",
    ),
    'glow': (
      ar: "أطفئ الأنوار",
      hint: "Flip a light and its neighbors to clear the board.",
    ),
    'wire': (
      ar: "وصلة كهرباء",
      hint: "Rotate the wires to carry power from left to right.",
    ),
    'basket': (
      ar: "المبلغ بالضبط",
      hint: "Pick coins that add up to the exact total.",
    ),
    'order': (
      ar: "رتّب بسرعة",
      hint: "Tap the scattered numbers in ascending order.",
    ),
    'pulse': (
      ar: "نقطة التوقيت",
      hint: "Stop the moving marker inside the lit zone.",
    ),
    'lanes': (
      ar: "مناورة",
      hint: "Switch lanes and dodge the barriers to survive.",
    ),
    'spark': (
      ar: "صيّاد الوميض",
      hint: "Catch each star before it jumps to a new spot.",
    ),
    'mirror': (
      ar: "تحدّي المرآة",
      hint: "Find the reflection across the glowing line.",
    ),
    'trail': (
      ar: "أثر الضوء",
      hint: "Study the path, then tap its steps in order.",
    ),
    'reflex': (
      ar: "إشارة الانطلاق",
      hint: "Wait for GO and test your reaction time.",
    ),
    'catcher': (
      ar: "مطر الجواهر",
      hint: "Move your basket under the falling gems.",
    ),
    'slide': (
      ar: "المربعات المنزلقة",
      hint: "Slide tiles into the gap to put the numbers back in order.",
    ),
    'vault': (
      ar: "خزنة الألوان",
      hint: "Deduce the hidden sequence from each row of clues.",
    ),
    'slices': (
      ar: "مبارزة الكسور",
      hint: "Compare shaded portions and choose the larger fraction.",
    ),
    'balance': (
      ar: "ميزان السماء",
      hint: "Find the missing weight that balances the scales.",
    ),
    'shapes': (
      ar: "عاصفة الأشكال",
      hint: "Count the requested shapes among colorful distractions.",
    ),
    'cups': (
      ar: "أين لونا؟",
      hint: "Follow the moving cups to find the hidden star.",
    ),
    'words': (
      ar: "رتّب الحروف",
      hint: "Read the clue and assemble the hidden word.",
    ),
  };

  static Future<String> document(String slug, {required bool arabic}) async {
    if (!labels.containsKey(slug)) throw Problem.unsupported;
    const scripts = ['questions.js', 'workshop.js', 'arcade.js', 'game.js'];
    final parts = await Future.wait([
      for (final file in ['game.html', 'game.css', ...scripts])
        rootBundle.loadString('assets/originals/$file'),
    ]);
    var html = parts[0]
        .replaceAll('__LANG__', arabic ? 'ar' : 'en')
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
