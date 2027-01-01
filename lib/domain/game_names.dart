/// Names of the packaged games and the built-in categories.
/// Arabic names live in packaged_catalog.dart.
abstract final class GameNames {
  static const games = <String, Map<String, ({String name, String hint})>>{
    'en': {
      'quiz': (
        name: 'Quiz Spark',
        hint: 'Pick the answer and discover a fact after every question.',
      ),
      'logic': (
        name: 'True or Twist',
        hint: 'Fact or fiction? Test your instincts and learn why.',
      ),
      'math': (
        name: 'Math Dash',
        hint: 'Solve arithmetic puzzles that grow with your skill.',
      ),
      'pattern': (
        name: 'Next Up',
        hint: 'Spot the hidden rule and complete the sequence.',
      ),
      'memory': (
        name: 'Echo Tiles',
        hint: 'Watch the lights and repeat their sequence.',
      ),
      'odd': (
        name: 'Odd Dot',
        hint: 'Find the odd shape as the grid gets trickier.',
      ),
      'ink': (
        name: 'Ink Shift',
        hint: 'Match the ink color and ignore the meaning of the word.',
      ),
      'twins': (
        name: 'Star Twins',
        hint:
            'Turn over the tiles and match pairs before you run out of turns.',
      ),
      'maze': (
        name: 'Pocket Maze',
        hint: 'Step through the maze and reach the diamond.',
      ),
      'glow': (
        name: 'Lights Down',
        hint: 'Flip a light and its neighbors to clear the board.',
      ),
      'wire': (
        name: 'Wire Way',
        hint: 'Rotate the wires to carry power from left to right.',
      ),
      'basket': (
        name: 'Exact Change',
        hint: 'Pick coins that add up to the exact total.',
      ),
      'order': (
        name: 'Number Rush',
        hint: 'Tap the scattered numbers in ascending order.',
      ),
      'pulse': (
        name: 'Pulse Stop',
        hint: 'Stop the moving marker inside the lit zone.',
      ),
      'lanes': (
        name: 'Lane Shift',
        hint: 'Switch lanes and dodge the barriers to survive.',
      ),
      'spark': (
        name: 'Spark Hunt',
        hint: 'Catch each star before it jumps to a new spot.',
      ),
      'mirror': (
        name: 'Mirror Point',
        hint: 'Find the reflection across the glowing line.',
      ),
      'trail': (
        name: 'Light Trail',
        hint: 'Study the path, then tap its steps in order.',
      ),
      'reflex': (
        name: 'Quick Signal',
        hint: 'Wait for GO and test your reaction time.',
      ),
      'catcher': (
        name: 'Gem Drop',
        hint: 'Move your basket under the falling gems.',
      ),
      'slide': (
        name: 'Slide Lab',
        hint: 'Slide tiles into the gap to put the numbers back in order.',
      ),
      'vault': (
        name: 'Color Vault',
        hint: 'Deduce the hidden sequence from each row of clues.',
      ),
      'slices': (
        name: 'Slice Duel',
        hint: 'Compare shaded portions and choose the larger fraction.',
      ),
      'balance': (
        name: 'Sky Scales',
        hint: 'Find the missing weight that balances the scales.',
      ),
      'shapes': (
        name: 'Shape Storm',
        hint: 'Count the requested shapes among colorful distractions.',
      ),
      'cups': (
        name: 'Where’s Luna?',
        hint: 'Follow the moving cups to find the hidden star.',
      ),
      'words': (
        name: 'Word Weave',
        hint: 'Read the clue and assemble the hidden word.',
      ),
    },
    'zh': {
      'quiz': (name: '知识火花', hint: '选出答案，每题之后学到一个小知识。'),
      'logic': (name: '真假难辨', hint: '真相还是骗局？考考直觉，了解原因。'),
      'math': (name: '速算冲刺', hint: '完成难度随你提升的算术题。'),
      'pattern': (name: '缺失的数字', hint: '找出隐藏规律，补全数列。'),
      'memory': (name: '记忆回声', hint: '看清灯光并重复顺序。'),
      'odd': (name: '鹰眼', hint: '在越来越难的网格中找出不同的图形。'),
      'ink': (name: '颜色陷阱', hint: '按文字的颜色选择，忽略它的意思。'),
      'twins': (name: '双子星', hint: '翻开方块，在次数用完前配对。'),
      'maze': (name: '宝藏迷宫', hint: '穿过迷宫，到达钻石。'),
      'glow': (name: '熄灯', hint: '翻转一盏灯及其相邻的灯，直到全部熄灭。'),
      'wire': (name: '接通电路', hint: '旋转电线，让电流从左到右。'),
      'basket': (name: '分毫不差', hint: '选出总和正好的硬币。'),
      'order': (name: '快速排序', hint: '按从小到大的顺序点击数字。'),
      'pulse': (name: '恰到好处', hint: '让移动的指针停在发光区域。'),
      'lanes': (name: '变道高手', hint: '变换车道，躲开障碍生存下去。'),
      'spark': (name: '追星猎手', hint: '在星星跳走之前抓住它。'),
      'mirror': (name: '镜像挑战', hint: '在发光线的另一侧找到镜像。'),
      'trail': (name: '光之轨迹', hint: '记住路线，再按顺序点击。'),
      'reflex': (name: '绿灯行', hint: '等待信号，测试你的反应速度。'),
      'catcher': (name: '宝石雨', hint: '把篮子移到落下的宝石下方。'),
      'slide': (name: '滑块拼图', hint: '把方块滑入空格，让数字重新有序。'),
      'vault': (name: '彩色密码箱', hint: '根据每条线索推出隐藏的顺序。'),
      'slices': (name: '分数对决', hint: '比较涂色部分，选出更大的分数。'),
      'balance': (name: '天空天平', hint: '找出让天平平衡的重量。'),
      'shapes': (name: '图形风暴', hint: '在缤纷的干扰中数出指定的图形。'),
      'cups': (name: '露娜在哪？', hint: '盯住移动的杯子，找到藏起来的星星。'),
      'words': (name: '拼字母', hint: '看提示，拼出隐藏的单词。'),
    },
    'hi': {
      'quiz': (
        name: 'ज्ञान की चिंगारी',
        hint: 'उत्तर चुनें और हर सवाल के बाद एक तथ्य जानें।',
      ),
      'logic': (
        name: 'सच या चाल',
        hint: 'सच या झूठ? अपनी समझ परखें और वजह जानें।',
      ),
      'math': (
        name: 'गणित की दौड़',
        hint: 'ऐसे सवाल हल करें जो आपके साथ कठिन होते जाएँ।',
      ),
      'pattern': (
        name: 'गुम संख्या',
        hint: 'छिपा नियम पहचानें और क्रम पूरा करें।',
      ),
      'memory': (
        name: 'यादों की गूँज',
        hint: 'बत्तियाँ देखें और उनका क्रम दोहराएँ।',
      ),
      'odd': (
        name: 'बाज़ की नज़र',
        hint: 'कठिन होते जाल में अलग आकृति ढूँढें।',
      ),
      'ink': (
        name: 'रंगों का धोखा',
        hint: 'स्याही का रंग चुनें, शब्द के अर्थ पर ध्यान न दें।',
      ),
      'twins': (
        name: 'जुड़वाँ तारे',
        hint: 'टाइलें पलटें और बारियाँ ख़त्म होने से पहले जोड़े मिलाएँ।',
      ),
      'maze': (
        name: 'ख़ज़ाने की भूलभुलैया',
        hint: 'भूलभुलैया पार करें और हीरे तक पहुँचें।',
      ),
      'glow': (
        name: 'बत्ती बुझाओ',
        hint: 'बत्ती और उसके पड़ोसी बदलकर सब बुझाएँ।',
      ),
      'wire': (
        name: 'तार जोड़ो',
        hint: 'तार घुमाकर बिजली बाएँ से दाएँ पहुँचाएँ।',
      ),
      'basket': (
        name: 'सही हिसाब',
        hint: 'ऐसे सिक्के चुनें जिनका जोड़ सही हो।',
      ),
      'order': (
        name: 'क्रम से',
        hint: 'बिखरी संख्याएँ छोटे से बड़े क्रम में छुएँ।',
      ),
      'pulse': (
        name: 'सही निशाना',
        hint: 'चलते निशान को चमकीले हिस्से में रोकें।',
      ),
      'lanes': (name: 'लेन बदलो', hint: 'लेन बदलें और बाधाओं से बचें।'),
      'spark': (name: 'तारा शिकारी', hint: 'तारे के कूदने से पहले उसे पकड़ें।'),
      'mirror': (
        name: 'दर्पण चुनौती',
        hint: 'चमकती रेखा के पार प्रतिबिंब ढूँढें।',
      ),
      'trail': (
        name: 'रोशनी की राह',
        hint: 'रास्ता देखें, फिर कदम क्रम से छुएँ।',
      ),
      'reflex': (
        name: 'हरी बत्ती',
        hint: 'संकेत का इंतज़ार करें और अपनी फुर्ती परखें।',
      ),
      'catcher': (
        name: 'रत्नों की बारिश',
        hint: 'टोकरी को गिरते रत्नों के नीचे लाएँ।',
      ),
      'slide': (
        name: 'सरकती पहेली',
        hint: 'टाइलें सरकाकर संख्याओं को क्रम में लगाएँ।',
      ),
      'vault': (name: 'रंगीन तिजोरी', hint: 'संकेतों से छिपा क्रम पता करें।'),
      'slices': (
        name: 'भिन्नों की टक्कर',
        hint: 'रंगे हिस्सों की तुलना करें और बड़ा भिन्न चुनें।',
      ),
      'balance': (
        name: 'आसमानी तराज़ू',
        hint: 'तराज़ू बराबर करने वाला वज़न ढूँढें।',
      ),
      'shapes': (
        name: 'आकृतियों का तूफ़ान',
        hint: 'रंगीन भटकाव के बीच माँगी गई आकृतियाँ गिनें।',
      ),
      'cups': (
        name: 'लूना कहाँ है?',
        hint: 'चलते कपों पर नज़र रखें और छिपा तारा ढूँढें।',
      ),
      'words': (name: 'अक्षर जोड़ो', hint: 'संकेत पढ़ें और छिपा शब्द बनाएँ।'),
    },
    'es': {
      'quiz': (
        name: 'Chispa Quiz',
        hint: 'Elige la respuesta y descubre un dato tras cada pregunta.',
      ),
      'logic': (
        name: 'Verdad o Trampa',
        hint: '¿Verdad o mentira? Pon a prueba tu instinto y aprende por qué.',
      ),
      'math': (
        name: 'Carrera Mental',
        hint: 'Resuelve cálculos que crecen con tu habilidad.',
      ),
      'pattern': (
        name: 'Número Perdido',
        hint: 'Descubre la regla oculta y completa la serie.',
      ),
      'memory': (
        name: 'Eco de Memoria',
        hint: 'Mira las luces y repite su secuencia.',
      ),
      'odd': (
        name: 'Ojo de Halcón',
        hint: 'Encuentra la forma distinta mientras la cuadrícula se complica.',
      ),
      'ink': (
        name: 'Tinta Tramposa',
        hint: 'Elige el color de la tinta e ignora lo que dice la palabra.',
      ),
      'twins': (
        name: 'Estrellas Gemelas',
        hint:
            'Da la vuelta a las fichas y empareja antes de quedarte sin turnos.',
      ),
      'maze': (
        name: 'Laberinto del Tesoro',
        hint: 'Recorre el laberinto y llega al diamante.',
      ),
      'glow': (
        name: 'Apaga Luces',
        hint: 'Cambia una luz y sus vecinas hasta apagar el tablero.',
      ),
      'wire': (
        name: 'Chispa y Cable',
        hint: 'Gira los cables para llevar la energía de izquierda a derecha.',
      ),
      'basket': (
        name: 'Cuenta Exacta',
        hint: 'Elige monedas que sumen el total exacto.',
      ),
      'order': (
        name: 'En Orden',
        hint: 'Toca los números dispersos de menor a mayor.',
      ),
      'pulse': (
        name: 'Punto Justo',
        hint: 'Detén el marcador dentro de la zona iluminada.',
      ),
      'lanes': (
        name: 'Cambio de Carril',
        hint: 'Cambia de carril y esquiva las barreras para sobrevivir.',
      ),
      'spark': (
        name: 'Cazaestrellas',
        hint: 'Atrapa cada estrella antes de que salte.',
      ),
      'mirror': (
        name: 'Reto del Espejo',
        hint: 'Encuentra el reflejo al otro lado de la línea brillante.',
      ),
      'trail': (
        name: 'Rastro de Luz',
        hint: 'Estudia el camino y toca sus pasos en orden.',
      ),
      'reflex': (
        name: 'Semáforo Verde',
        hint: 'Espera la señal y mide tu tiempo de reacción.',
      ),
      'catcher': (
        name: 'Lluvia de Gemas',
        hint: 'Mueve la cesta bajo las gemas que caen.',
      ),
      'slide': (
        name: 'Puzle Deslizante',
        hint: 'Desliza las fichas al hueco para ordenar los números.',
      ),
      'vault': (
        name: 'Caja de Colores',
        hint: 'Deduce la secuencia oculta con cada pista.',
      ),
      'slices': (
        name: 'Duelo de Fracciones',
        hint: 'Compara las partes sombreadas y elige la fracción mayor.',
      ),
      'balance': (
        name: 'Balanza del Cielo',
        hint: 'Encuentra el peso que equilibra la balanza.',
      ),
      'shapes': (
        name: 'Tormenta de Formas',
        hint: 'Cuenta las formas pedidas entre distracciones de colores.',
      ),
      'cups': (
        name: '¿Dónde está Luna?',
        hint: 'Sigue los vasos en movimiento y encuentra la estrella.',
      ),
      'words': (
        name: 'Letras Revueltas',
        hint: 'Lee la pista y forma la palabra oculta.',
      ),
    },
    'fr': {
      'quiz': (
        name: 'Étincelle Quiz',
        hint: 'Choisis la réponse et découvre une info après chaque question.',
      ),
      'logic': (
        name: 'Vrai ou Piège',
        hint: 'Vrai ou faux ? Teste ton instinct et apprends pourquoi.',
      ),
      'math': (
        name: 'Calcul Éclair',
        hint: 'Résous des calculs qui évoluent avec ton niveau.',
      ),
      'pattern': (
        name: 'Nombre Manquant',
        hint: 'Trouve la règle cachée et complète la suite.',
      ),
      'memory': (
        name: 'Écho Mémoire',
        hint: 'Observe les lumières et répète leur séquence.',
      ),
      'odd': (
        name: 'Œil de Faucon',
        hint:
            'Trouve la forme différente dans une grille de plus en plus difficile.',
      ),
      'ink': (
        name: 'Encre Trompeuse',
        hint: 'Choisis la couleur de l’encre et ignore le sens du mot.',
      ),
      'twins': (
        name: 'Étoiles Jumelles',
        hint:
            'Retourne les cartes et forme les paires avant la fin des essais.',
      ),
      'maze': (
        name: 'Labyrinthe au Trésor',
        hint: 'Traverse le labyrinthe et atteins le diamant.',
      ),
      'glow': (
        name: 'Extinction',
        hint: 'Inverse une lumière et ses voisines pour tout éteindre.',
      ),
      'wire': (
        name: 'Court-Circuit',
        hint: 'Tourne les fils pour amener le courant de gauche à droite.',
      ),
      'basket': (
        name: 'Compte Juste',
        hint: 'Choisis les pièces qui font le total exact.',
      ),
      'order': (
        name: 'Dans l’Ordre',
        hint: 'Touche les nombres éparpillés dans l’ordre croissant.',
      ),
      'pulse': (
        name: 'Pile au Centre',
        hint: 'Arrête le curseur dans la zone lumineuse.',
      ),
      'lanes': (
        name: 'Change de Voie',
        hint: 'Change de voie et évite les barrières pour survivre.',
      ),
      'spark': (
        name: 'Chasseur d’Étoiles',
        hint: 'Attrape chaque étoile avant qu’elle ne saute ailleurs.',
      ),
      'mirror': (
        name: 'Défi Miroir',
        hint: 'Trouve le reflet de l’autre côté de la ligne lumineuse.',
      ),
      'trail': (
        name: 'Trace Lumineuse',
        hint: 'Étudie le chemin puis touche ses étapes dans l’ordre.',
      ),
      'reflex': (
        name: 'Feu Vert',
        hint: 'Attends le signal et teste tes réflexes.',
      ),
      'catcher': (
        name: 'Pluie de Joyaux',
        hint: 'Déplace ton panier sous les joyaux qui tombent.',
      ),
      'slide': (
        name: 'Taquin',
        hint:
            'Glisse les pièces dans le vide pour remettre les nombres en ordre.',
      ),
      'vault': (
        name: 'Coffre Coloré',
        hint: 'Déduis la séquence cachée grâce aux indices.',
      ),
      'slices': (
        name: 'Duel de Fractions',
        hint: 'Compare les parts colorées et choisis la plus grande fraction.',
      ),
      'balance': (
        name: 'Balance Céleste',
        hint: 'Trouve le poids manquant qui équilibre la balance.',
      ),
      'shapes': (
        name: 'Tempête de Formes',
        hint: 'Compte les formes demandées parmi les distractions.',
      ),
      'cups': (
        name: 'Où est Luna ?',
        hint: 'Suis les gobelets et retrouve l’étoile cachée.',
      ),
      'words': (
        name: 'Lettres Mêlées',
        hint: 'Lis l’indice et reconstitue le mot caché.',
      ),
    },
    'bn': {
      'quiz': (
        name: 'জ্ঞানের স্ফুলিঙ্গ',
        hint: 'উত্তর বাছো আর প্রতি প্রশ্নের পর একটি তথ্য জানো।',
      ),
      'logic': (
        name: 'সত্য না ফাঁদ',
        hint: 'সত্য না মিথ্যা? নিজেকে যাচাই করো, কারণ জানো।',
      ),
      'math': (
        name: 'অঙ্কের দৌড়',
        hint: 'তোমার দক্ষতার সঙ্গে বাড়তে থাকা অঙ্ক সমাধান করো।',
      ),
      'pattern': (
        name: 'হারানো সংখ্যা',
        hint: 'লুকানো নিয়ম খুঁজে ধারাটি পূর্ণ করো।',
      ),
      'memory': (
        name: 'স্মৃতির প্রতিধ্বনি',
        hint: 'আলো দেখো আর একই ক্রমে চাপো।',
      ),
      'odd': (
        name: 'বাজপাখির চোখ',
        hint: 'কঠিন হতে থাকা ছকে ভিন্ন আকৃতিটি খুঁজো।',
      ),
      'ink': (
        name: 'রঙের ধোঁকা',
        hint: 'কালির রং মেলাও, শব্দের অর্থ ভুলে যাও।',
      ),
      'twins': (
        name: 'যমজ তারা',
        hint: 'সুযোগ শেষ হওয়ার আগে টাইল উল্টে জোড়া মেলাও।',
      ),
      'maze': (
        name: 'গুপ্তধনের গোলকধাঁধা',
        hint: 'গোলকধাঁধা পেরিয়ে হীরার কাছে পৌঁছাও।',
      ),
      'glow': (
        name: 'আলো নেভাও',
        hint: 'একটি আলো ও তার পাশেরগুলো বদলে সব নেভাও।',
      ),
      'wire': (
        name: 'তার জোড়া',
        hint: 'তার ঘুরিয়ে বাম থেকে ডানে বিদ্যুৎ নাও।',
      ),
      'basket': (name: 'ঠিক হিসাব', hint: 'ঠিক যোগফলের মুদ্রা বেছে নাও।'),
      'order': (
        name: 'ক্রমে সাজাও',
        hint: 'ছড়ানো সংখ্যাগুলো ছোট থেকে বড় ক্রমে চাপো।',
      ),
      'pulse': (
        name: 'নিখুঁত মুহূর্ত',
        hint: 'চলমান চিহ্নটি আলোকিত অংশে থামাও।',
      ),
      'lanes': (name: 'লেন বদল', hint: 'লেন বদলাও আর বাধা এড়িয়ে টিকে থাকো।'),
      'spark': (name: 'তারা শিকারি', hint: 'সরে যাওয়ার আগেই তারাটি ধরো।'),
      'mirror': (
        name: 'আয়না চ্যালেঞ্জ',
        hint: 'উজ্জ্বল রেখার ওপারে প্রতিফলন খুঁজো।',
      ),
      'trail': (name: 'আলোর পথ', hint: 'পথটি দেখো, তারপর ক্রমে চাপো।'),
      'reflex': (
        name: 'সবুজ সংকেত',
        hint: 'সংকেতের অপেক্ষা করো, প্রতিক্রিয়া যাচাই করো।',
      ),
      'catcher': (name: 'রত্নবৃষ্টি', hint: 'পড়ন্ত রত্নের নিচে ঝুড়ি নাও।'),
      'slide': (
        name: 'সরানো ধাঁধা',
        hint: 'ফাঁকা ঘরে টাইল সরিয়ে সংখ্যা সাজাও।',
      ),
      'vault': (
        name: 'রঙিন সিন্দুক',
        hint: 'প্রতিটি সূত্র থেকে লুকানো ক্রম বের করো।',
      ),
      'slices': (
        name: 'ভগ্নাংশের লড়াই',
        hint: 'রঙিন অংশ তুলনা করে বড় ভগ্নাংশ বাছো।',
      ),
      'balance': (
        name: 'আকাশের দাঁড়িপাল্লা',
        hint: 'দাঁড়িপাল্লা সমান করার ওজন খুঁজো।',
      ),
      'shapes': (
        name: 'আকৃতির ঝড়',
        hint: 'রঙিন বিভ্রান্তির মধ্যে নির্দিষ্ট আকৃতি গোনো।',
      ),
      'cups': (
        name: 'লুনা কোথায়?',
        hint: 'চলন্ত কাপ অনুসরণ করে লুকানো তারা খুঁজো।',
      ),
      'words': (name: 'অক্ষর সাজাও', hint: 'সূত্র পড়ে লুকানো শব্দটি বানাও।'),
    },
    'pt': {
      'quiz': (
        name: 'Faísca Quiz',
        hint: 'Escolha a resposta e descubra um fato após cada pergunta.',
      ),
      'logic': (
        name: 'Verdade ou Truque',
        hint: 'Verdade ou mentira? Teste seu instinto e aprenda o motivo.',
      ),
      'math': (
        name: 'Corrida da Conta',
        hint: 'Resolva contas que crescem com a sua habilidade.',
      ),
      'pattern': (
        name: 'Número Perdido',
        hint: 'Descubra a regra oculta e complete a sequência.',
      ),
      'memory': (
        name: 'Eco da Memória',
        hint: 'Observe as luzes e repita a sequência.',
      ),
      'odd': (
        name: 'Olho de Águia',
        hint: 'Ache a forma diferente enquanto a grade fica mais difícil.',
      ),
      'ink': (
        name: 'Tinta Enganosa',
        hint: 'Escolha a cor da tinta e ignore o que a palavra diz.',
      ),
      'twins': (
        name: 'Estrelas Gêmeas',
        hint: 'Vire as peças e forme pares antes que as tentativas acabem.',
      ),
      'maze': (
        name: 'Labirinto do Tesouro',
        hint: 'Atravesse o labirinto e chegue ao diamante.',
      ),
      'glow': (
        name: 'Apague as Luzes',
        hint: 'Inverta uma luz e suas vizinhas até apagar tudo.',
      ),
      'wire': (
        name: 'Liga-Fios',
        hint: 'Gire os fios para levar energia da esquerda para a direita.',
      ),
      'basket': (
        name: 'Conta Exata',
        hint: 'Escolha moedas que somem o total exato.',
      ),
      'order': (
        name: 'Em Ordem',
        hint: 'Toque nos números espalhados em ordem crescente.',
      ),
      'pulse': (
        name: 'Ponto Certo',
        hint: 'Pare o marcador dentro da área iluminada.',
      ),
      'lanes': (
        name: 'Troca de Faixa',
        hint: 'Troque de faixa e desvie das barreiras para sobreviver.',
      ),
      'spark': (
        name: 'Caça-Estrelas',
        hint: 'Pegue cada estrela antes que ela pule.',
      ),
      'mirror': (
        name: 'Desafio do Espelho',
        hint: 'Encontre o reflexo do outro lado da linha brilhante.',
      ),
      'trail': (
        name: 'Rastro de Luz',
        hint: 'Estude o caminho e toque os passos em ordem.',
      ),
      'reflex': (
        name: 'Sinal Verde',
        hint: 'Espere o sinal e teste seu tempo de reação.',
      ),
      'catcher': (
        name: 'Chuva de Joias',
        hint: 'Mova a cesta para baixo das joias que caem.',
      ),
      'slide': (
        name: 'Quebra-Cabeça Deslizante',
        hint: 'Deslize as peças para o vazio e ordene os números.',
      ),
      'vault': (
        name: 'Cofre de Cores',
        hint: 'Deduza a sequência oculta com cada pista.',
      ),
      'slices': (
        name: 'Duelo de Frações',
        hint: 'Compare as partes pintadas e escolha a maior fração.',
      ),
      'balance': (
        name: 'Balança do Céu',
        hint: 'Encontre o peso que equilibra a balança.',
      ),
      'shapes': (
        name: 'Tempestade de Formas',
        hint: 'Conte as formas pedidas entre distrações coloridas.',
      ),
      'cups': (
        name: 'Cadê a Luna?',
        hint: 'Siga os copos e encontre a estrela escondida.',
      ),
      'words': (
        name: 'Letras Misturadas',
        hint: 'Leia a dica e monte a palavra escondida.',
      ),
    },
    'ru': {
      'quiz': (
        name: 'Искра знаний',
        hint: 'Выбери ответ и узнай факт после каждого вопроса.',
      ),
      'logic': (
        name: 'Правда или уловка',
        hint: 'Правда или вымысел? Проверь интуицию и узнай почему.',
      ),
      'math': (
        name: 'Быстрый счёт',
        hint: 'Решай примеры, которые растут вместе с тобой.',
      ),
      'pattern': (
        name: 'Пропавшее число',
        hint: 'Найди скрытое правило и продолжи ряд.',
      ),
      'memory': (
        name: 'Эхо памяти',
        hint: 'Следи за огнями и повтори их порядок.',
      ),
      'odd': (
        name: 'Соколиный глаз',
        hint: 'Найди лишнюю фигуру, пока сетка усложняется.',
      ),
      'ink': (
        name: 'Обман чернил',
        hint: 'Выбирай цвет чернил и не смотри на смысл слова.',
      ),
      'twins': (
        name: 'Звёздные близнецы',
        hint: 'Открывай карточки и собирай пары, пока есть ходы.',
      ),
      'maze': (
        name: 'Лабиринт сокровищ',
        hint: 'Пройди лабиринт и доберись до алмаза.',
      ),
      'glow': (
        name: 'Гаси свет',
        hint: 'Переключай огонь и соседей, пока всё не погаснет.',
      ),
      'wire': (
        name: 'Проводка',
        hint: 'Поверни провода, чтобы ток шёл слева направо.',
      ),
      'basket': (
        name: 'Точная сумма',
        hint: 'Выбери монеты, которые дают точную сумму.',
      ),
      'order': (name: 'По порядку', hint: 'Нажимай числа по возрастанию.'),
      'pulse': (
        name: 'Точно в цель',
        hint: 'Останови указатель в светлой зоне.',
      ),
      'lanes': (
        name: 'Смена полосы',
        hint: 'Меняй полосы и уклоняйся от барьеров.',
      ),
      'spark': (
        name: 'Ловец звёзд',
        hint: 'Лови звезду, пока она не прыгнула.',
      ),
      'mirror': (
        name: 'Зеркальный вызов',
        hint: 'Найди отражение за светящейся линией.',
      ),
      'trail': (
        name: 'След света',
        hint: 'Запомни путь и нажми шаги по порядку.',
      ),
      'reflex': (
        name: 'Зелёный свет',
        hint: 'Дождись сигнала и проверь реакцию.',
      ),
      'catcher': (
        name: 'Дождь самоцветов',
        hint: 'Подставляй корзину под падающие самоцветы.',
      ),
      'slide': (
        name: 'Пятнашки',
        hint: 'Двигай плитки в пустую клетку и расставь числа.',
      ),
      'vault': (
        name: 'Цветной сейф',
        hint: 'Вычисли скрытый порядок по подсказкам.',
      ),
      'slices': (
        name: 'Дуэль дробей',
        hint: 'Сравни закрашенные части и выбери большую дробь.',
      ),
      'balance': (
        name: 'Небесные весы',
        hint: 'Найди вес, который уравновесит весы.',
      ),
      'shapes': (
        name: 'Буря фигур',
        hint: 'Считай нужные фигуры среди пёстрых помех.',
      ),
      'cups': (name: 'Где Луна?', hint: 'Следи за стаканами и найди звезду.'),
      'words': (
        name: 'Собери буквы',
        hint: 'Прочитай подсказку и собери слово.',
      ),
    },
    'ur': {
      'quiz': (
        name: 'علم کی چنگاری',
        hint: 'جواب چنیں اور ہر سوال کے بعد ایک حقیقت جانیں۔',
      ),
      'logic': (
        name: 'سچ یا چال',
        hint: 'سچ یا جھوٹ؟ اپنی سمجھ آزمائیں اور وجہ جانیں۔',
      ),
      'math': (
        name: 'حساب کی دوڑ',
        hint: 'ایسے سوال حل کریں جو آپ کے ساتھ مشکل ہوتے جائیں۔',
      ),
      'pattern': (
        name: 'گمشدہ عدد',
        hint: 'چھپا اصول پہچانیں اور سلسلہ مکمل کریں۔',
      ),
      'memory': (
        name: 'یاد کی گونج',
        hint: 'بتیاں دیکھیں اور ان کی ترتیب دہرائیں۔',
      ),
      'odd': (
        name: 'عقاب کی نظر',
        hint: 'مشکل ہوتے خانوں میں مختلف شکل تلاش کریں۔',
      ),
      'ink': (
        name: 'رنگوں کا دھوکا',
        hint: 'سیاہی کا رنگ چنیں اور لفظ کے معنی نظر انداز کریں۔',
      ),
      'twins': (
        name: 'جڑواں ستارے',
        hint: 'ٹائلیں پلٹیں اور باریاں ختم ہونے سے پہلے جوڑے ملائیں۔',
      ),
      'maze': (
        name: 'خزانے کی بھول بھلیاں',
        hint: 'بھول بھلیاں پار کر کے ہیرے تک پہنچیں۔',
      ),
      'glow': (
        name: 'بتی بجھاؤ',
        hint: 'بتی اور اس کے پڑوسی بدل کر سب بجھا دیں۔',
      ),
      'wire': (
        name: 'تار جوڑو',
        hint: 'تار گھما کر بجلی بائیں سے دائیں لے جائیں۔',
      ),
      'basket': (
        name: 'پورا حساب',
        hint: 'ایسے سکے چنیں جن کا مجموعہ بالکل صحیح ہو۔',
      ),
      'order': (
        name: 'ترتیب سے',
        hint: 'بکھرے اعداد چھوٹے سے بڑے کی ترتیب میں دبائیں۔',
      ),
      'pulse': (
        name: 'صحیح نشانہ',
        hint: 'حرکت کرتے نشان کو روشن حصے میں روکیں۔',
      ),
      'lanes': (name: 'لین بدلو', hint: 'لین بدلیں اور رکاوٹوں سے بچیں۔'),
      'spark': (
        name: 'ستارہ شکاری',
        hint: 'ستارے کے چھلانگ لگانے سے پہلے اسے پکڑیں۔',
      ),
      'mirror': (name: 'آئینہ چیلنج', hint: 'چمکتی لکیر کے پار عکس تلاش کریں۔'),
      'trail': (
        name: 'روشنی کی راہ',
        hint: 'راستہ دیکھیں، پھر قدم ترتیب سے دبائیں۔',
      ),
      'reflex': (
        name: 'سبز اشارہ',
        hint: 'اشارے کا انتظار کریں اور اپنی پھرتی آزمائیں۔',
      ),
      'catcher': (
        name: 'جواہرات کی بارش',
        hint: 'ٹوکری گرتے جواہرات کے نیچے لائیں۔',
      ),
      'slide': (
        name: 'سرکتی پہیلی',
        hint: 'ٹائلیں سرکا کر اعداد ترتیب میں لائیں۔',
      ),
      'vault': (name: 'رنگین تجوری', hint: 'اشاروں سے چھپی ترتیب معلوم کریں۔'),
      'slices': (
        name: 'کسروں کا مقابلہ',
        hint: 'رنگین حصوں کا موازنہ کریں اور بڑی کسر چنیں۔',
      ),
      'balance': (
        name: 'آسمانی ترازو',
        hint: 'ترازو برابر کرنے والا وزن تلاش کریں۔',
      ),
      'shapes': (
        name: 'شکلوں کا طوفان',
        hint: 'رنگین شکلوں میں سے مطلوبہ شکلیں گنیں۔',
      ),
      'cups': (
        name: 'لونا کہاں ہے؟',
        hint: 'چلتے کپوں پر نظر رکھیں اور چھپا ستارہ ڈھونڈیں۔',
      ),
      'words': (name: 'حروف جوڑو', hint: 'اشارہ پڑھیں اور چھپا لفظ بنائیں۔'),
    },
    'id': {
      'quiz': (
        name: 'Percikan Kuis',
        hint: 'Pilih jawaban dan temukan fakta setelah tiap pertanyaan.',
      ),
      'logic': (
        name: 'Fakta atau Tipuan',
        hint: 'Fakta atau tipuan? Uji instingmu dan pelajari alasannya.',
      ),
      'math': (
        name: 'Adu Hitung',
        hint: 'Selesaikan hitungan yang makin sulit seiring kemampuanmu.',
      ),
      'pattern': (
        name: 'Angka Hilang',
        hint: 'Temukan pola tersembunyi dan lengkapi deretnya.',
      ),
      'memory': (
        name: 'Gema Ingatan',
        hint: 'Perhatikan lampu dan ulangi urutannya.',
      ),
      'odd': (
        name: 'Mata Elang',
        hint: 'Temukan bentuk yang berbeda saat kotaknya makin rumit.',
      ),
      'ink': (
        name: 'Tinta Menipu',
        hint: 'Cocokkan warna tinta dan abaikan arti katanya.',
      ),
      'twins': (
        name: 'Bintang Kembar',
        hint: 'Balik ubin dan cocokkan pasangan sebelum giliran habis.',
      ),
      'maze': (
        name: 'Labirin Harta',
        hint: 'Susuri labirin dan raih berliannya.',
      ),
      'glow': (
        name: 'Padam Lampu',
        hint: 'Balik lampu dan tetangganya sampai semua padam.',
      ),
      'wire': (
        name: 'Sambung Kabel',
        hint: 'Putar kabel agar listrik mengalir dari kiri ke kanan.',
      ),
      'basket': (
        name: 'Pas Jumlahnya',
        hint: 'Pilih koin yang jumlahnya tepat.',
      ),
      'order': (
        name: 'Urut Cepat',
        hint: 'Ketuk angka acak dari yang terkecil.',
      ),
      'pulse': (
        name: 'Titik Tepat',
        hint: 'Hentikan penanda di dalam zona terang.',
      ),
      'lanes': (
        name: 'Ganti Jalur',
        hint: 'Pindah jalur dan hindari rintangan agar bertahan.',
      ),
      'spark': (
        name: 'Pemburu Bintang',
        hint: 'Tangkap tiap bintang sebelum berpindah.',
      ),
      'mirror': (
        name: 'Tantangan Cermin',
        hint: 'Temukan pantulan di seberang garis bercahaya.',
      ),
      'trail': (
        name: 'Jejak Cahaya',
        hint: 'Pelajari jalurnya lalu ketuk langkahnya berurutan.',
      ),
      'reflex': (
        name: 'Lampu Hijau',
        hint: 'Tunggu tanda dan uji waktu reaksimu.',
      ),
      'catcher': (
        name: 'Hujan Permata',
        hint: 'Gerakkan keranjang ke bawah permata yang jatuh.',
      ),
      'slide': (
        name: 'Puzzle Geser',
        hint: 'Geser ubin ke celah untuk mengurutkan angka.',
      ),
      'vault': (
        name: 'Brankas Warna',
        hint: 'Simpulkan urutan tersembunyi dari setiap petunjuk.',
      ),
      'slices': (
        name: 'Duel Pecahan',
        hint: 'Bandingkan bagian berwarna dan pilih pecahan terbesar.',
      ),
      'balance': (
        name: 'Timbangan Langit',
        hint: 'Temukan berat yang menyeimbangkan timbangan.',
      ),
      'shapes': (
        name: 'Badai Bentuk',
        hint: 'Hitung bentuk yang diminta di antara pengecoh.',
      ),
      'cups': (
        name: 'Di Mana Luna?',
        hint: 'Ikuti gelas yang bergerak dan temukan bintangnya.',
      ),
      'words': (
        name: 'Acak Huruf',
        hint: 'Baca petunjuk dan susun kata tersembunyi.',
      ),
    },
    'de': {
      'quiz': (
        name: 'Quizfunke',
        hint: 'Wähle die Antwort und entdecke nach jeder Frage einen Fakt.',
      ),
      'logic': (
        name: 'Wahr oder Trick',
        hint: 'Fakt oder Märchen? Teste dein Gespür und erfahre, warum.',
      ),
      'math': (
        name: 'Rechensprint',
        hint: 'Löse Rechenaufgaben, die mit deinem Können wachsen.',
      ),
      'pattern': (
        name: 'Fehlende Zahl',
        hint: 'Finde die verborgene Regel und ergänze die Reihe.',
      ),
      'memory': (
        name: 'Gedächtnisecho',
        hint: 'Beobachte die Lichter und wiederhole ihre Folge.',
      ),
      'odd': (
        name: 'Falkenauge',
        hint: 'Finde die andere Form, während das Raster schwieriger wird.',
      ),
      'ink': (
        name: 'Farbfalle',
        hint: 'Wähle die Farbe der Schrift und ignoriere das Wort.',
      ),
      'twins': (
        name: 'Sternenzwillinge',
        hint: 'Decke Karten auf und finde Paare, bevor die Züge ausgehen.',
      ),
      'maze': (
        name: 'Schatzlabyrinth',
        hint: 'Gehe durch das Labyrinth und erreiche den Diamanten.',
      ),
      'glow': (
        name: 'Licht aus',
        hint: 'Schalte ein Licht und seine Nachbarn um, bis alles dunkel ist.',
      ),
      'wire': (
        name: 'Kabelsalat',
        hint: 'Drehe die Kabel, damit Strom von links nach rechts fließt.',
      ),
      'basket': (
        name: 'Genau gezählt',
        hint: 'Wähle Münzen, die genau die Summe ergeben.',
      ),
      'order': (
        name: 'Der Reihe nach',
        hint: 'Tippe die verstreuten Zahlen der Größe nach an.',
      ),
      'pulse': (
        name: 'Punktlandung',
        hint: 'Stoppe den Zeiger in der leuchtenden Zone.',
      ),
      'lanes': (
        name: 'Spurwechsel',
        hint: 'Wechsle die Spur und weiche den Hindernissen aus.',
      ),
      'spark': (
        name: 'Sternenfänger',
        hint: 'Fang jeden Stern, bevor er weiterspringt.',
      ),
      'mirror': (
        name: 'Spiegelduell',
        hint: 'Finde das Spiegelbild hinter der leuchtenden Linie.',
      ),
      'trail': (
        name: 'Lichtspur',
        hint: 'Präge dir den Weg ein und tippe die Schritte der Reihe nach.',
      ),
      'reflex': (
        name: 'Grünes Licht',
        hint: 'Warte auf LOS und teste deine Reaktionszeit.',
      ),
      'catcher': (
        name: 'Juwelenregen',
        hint: 'Bewege deinen Korb unter die fallenden Juwelen.',
      ),
      'slide': (
        name: 'Schiebepuzzle',
        hint: 'Schiebe die Steine in die Lücke und ordne die Zahlen.',
      ),
      'vault': (
        name: 'Farbtresor',
        hint: 'Erschließe die verborgene Folge aus den Hinweisen.',
      ),
      'slices': (
        name: 'Bruchduell',
        hint: 'Vergleiche die Anteile und wähle den größeren Bruch.',
      ),
      'balance': (
        name: 'Himmelswaage',
        hint: 'Finde das fehlende Gewicht für das Gleichgewicht.',
      ),
      'shapes': (
        name: 'Formensturm',
        hint: 'Zähle die gesuchten Formen zwischen bunten Ablenkungen.',
      ),
      'cups': (
        name: 'Wo ist Luna?',
        hint: 'Folge den Bechern und finde den versteckten Stern.',
      ),
      'words': (
        name: 'Buchstabensalat',
        hint: 'Lies den Hinweis und bilde das gesuchte Wort.',
      ),
    },
  };

  /// Keyed by the English name sent by the server.
  static const categories = <String, Map<String, String>>{
    'zh': {
      'Racing': '竞速',
      'Puzzle': '益智',
      'Physics': '物理',
      'Arcade': '街机',
      'Sports': '体育',
      'Strategy': '策略',
      'Trivia': '知识问答',
      'Numbers': '数字',
      'Memory & focus': '记忆与专注',
    },
    'hi': {
      'Racing': 'रेसिंग',
      'Puzzle': 'पहेली',
      'Physics': 'भौतिकी',
      'Arcade': 'आर्केड',
      'Sports': 'खेल',
      'Strategy': 'रणनीति',
      'Trivia': 'सामान्य ज्ञान',
      'Numbers': 'संख्याएँ',
      'Memory & focus': 'याददाश्त और ध्यान',
    },
    'es': {
      'Racing': 'Carreras',
      'Puzzle': 'Puzles',
      'Physics': 'Física',
      'Arcade': 'Arcade',
      'Sports': 'Deportes',
      'Strategy': 'Estrategia',
      'Trivia': 'Trivia',
      'Numbers': 'Números',
      'Memory & focus': 'Memoria y atención',
    },
    'fr': {
      'Racing': 'Course',
      'Puzzle': 'Réflexion',
      'Physics': 'Physique',
      'Arcade': 'Arcade',
      'Sports': 'Sport',
      'Strategy': 'Stratégie',
      'Trivia': 'Culture générale',
      'Numbers': 'Nombres',
      'Memory & focus': 'Mémoire et attention',
    },
    'bn': {
      'Racing': 'রেসিং',
      'Puzzle': 'ধাঁধা',
      'Physics': 'পদার্থবিদ্যা',
      'Arcade': 'আর্কেড',
      'Sports': 'খেলাধুলা',
      'Strategy': 'কৌশল',
      'Trivia': 'সাধারণ জ্ঞান',
      'Numbers': 'সংখ্যা',
      'Memory & focus': 'স্মৃতি ও মনোযোগ',
    },
    'pt': {
      'Racing': 'Corrida',
      'Puzzle': 'Quebra-cabeça',
      'Physics': 'Física',
      'Arcade': 'Arcade',
      'Sports': 'Esportes',
      'Strategy': 'Estratégia',
      'Trivia': 'Curiosidades',
      'Numbers': 'Números',
      'Memory & focus': 'Memória e foco',
    },
    'ru': {
      'Racing': 'Гонки',
      'Puzzle': 'Головоломки',
      'Physics': 'Физика',
      'Arcade': 'Аркады',
      'Sports': 'Спорт',
      'Strategy': 'Стратегии',
      'Trivia': 'Викторины',
      'Numbers': 'Числа',
      'Memory & focus': 'Память и внимание',
    },
    'ur': {
      'Racing': 'ریسنگ',
      'Puzzle': 'پہیلی',
      'Physics': 'فزکس',
      'Arcade': 'آرکیڈ',
      'Sports': 'کھیل',
      'Strategy': 'حکمت عملی',
      'Trivia': 'معلومات عامہ',
      'Numbers': 'اعداد',
      'Memory & focus': 'یادداشت اور توجہ',
    },
    'id': {
      'Racing': 'Balapan',
      'Puzzle': 'Teka-teki',
      'Physics': 'Fisika',
      'Arcade': 'Arkade',
      'Sports': 'Olahraga',
      'Strategy': 'Strategi',
      'Trivia': 'Trivia',
      'Numbers': 'Angka',
      'Memory & focus': 'Memori & fokus',
    },
    'de': {
      'Racing': 'Rennspiele',
      'Puzzle': 'Puzzle',
      'Physics': 'Physik',
      'Arcade': 'Arcade',
      'Sports': 'Sport',
      'Strategy': 'Strategie',
      'Trivia': 'Quiz',
      'Numbers': 'Zahlen',
      'Memory & focus': 'Gedächtnis & Fokus',
    },
  };
}
