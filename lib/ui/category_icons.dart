import 'package:flutter/material.dart';

import '../data/database.dart';
import 'app_icons.dart';

/// Icone tra cui scegliere per una categoria: chiave salvata -> disegno.
const categoryIconChoices = <String, IconData>{
  'cart': Icons.shopping_cart_outlined,
  'food': Icons.restaurant_outlined,
  'coffee': Icons.local_cafe_outlined,
  'fuel': Icons.local_gas_station_outlined,
  'car': Icons.directions_car_outlined,
  'train': Icons.train_outlined,
  'flight': Icons.flight_outlined,
  'home': Icons.home_outlined,
  'power': Icons.bolt_outlined,
  'water': Icons.water_drop_outlined,
  'wifi': Icons.wifi,
  'phone': Icons.smartphone_outlined,
  'health': Icons.medical_services_outlined,
  'pharmacy': Icons.local_pharmacy_outlined,
  'pets': Icons.pets_outlined,
  'school': Icons.school_outlined,
  'sport': Icons.fitness_center_outlined,
  'movie': Icons.movie_outlined,
  'music': Icons.music_note_outlined,
  'clothes': Icons.checkroom_outlined,
  'kids': Icons.child_care_outlined,
  'gift': Icons.card_giftcard_outlined,
  'party': Icons.celebration_outlined,
  'book': Icons.menu_book_outlined,
  'tools': Icons.build_outlined,
  'beauty': Icons.spa_outlined,
  'savings': Icons.savings_outlined,
  'bank': Icons.account_balance_outlined,
  'atm': Icons.atm_outlined,
  'card': Icons.credit_card_outlined,
  'bill': Icons.receipt_long_outlined,
  'subscription': Icons.subscriptions_outlined,
  'shield': Icons.security_outlined,
  'work': Icons.work_outline,
  'income': Icons.payments_outlined,
  'other': Icons.more_horiz,
};

/// Colori tra cui scegliere (valori ARGB).
const categoryColorChoices = <int>[
  // Verdi e azzurri
  0xFF0F766E, 0xFF16A34A, 0xFF65A30D, 0xFF84CC16, 0xFF059669, 0xFF14B8A6,
  0xFF0891B2, 0xFF06B6D4, 0xFF0EA5E9, 0xFF2563EB, 0xFF1E3A8A, 0xFF4F46E5,
  // Viola, rosa e rossi
  0xFF7C3AED, 0xFF9333EA, 0xFFC026D3, 0xFFDB2777, 0xFFE11D48, 0xFFDC2626,
  // Arancio, gialli e marroni
  0xFFEA580C, 0xFFF97316, 0xFFF59E0B, 0xFFCA8A04, 0xFFEAB308, 0xFF92400E,
  // Neutri
  0xFF78350F, 0xFF64748B, 0xFF475569, 0xFF334155, 0xFF78716C, 0xFF000000,
];

/// Primo colore della tavolozza non ancora usato da [used]; finiti i colori, riparte dall'inizio.
int freeCategoryColor(Iterable<int?> used) {
  final taken = used.whereType<int>().toSet();
  for (final c in categoryColorChoices) {
    if (!taken.contains(c)) return c;
  }
  return categoryColorChoices[taken.length % categoryColorChoices.length];
}

/// Se la categoria non ha un'icona scelta, ne propone una dal nome (parole chiave).
String? guessIconKey(String name, String kind) {
  // "Alloggio › Bollette": conta prima la parte più specifica (l'ultima).
  final parts = name
      .split('›')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();
  if (parts.length > 1) {
    for (final part in parts.reversed) {
      final k = _guess(part.toLowerCase());
      if (k != null) return k;
    }
  }
  return _guess(name.toLowerCase()) ?? (kind == 'income' ? 'income' : null);
}

String? _guess(String n) {
  const rules = <List<String>>[
    ['cibo', 'spesa', 'aliment', 'supermerc', 'coop'], // -> cart
    ['ristor', 'pranzo', 'cena', 'pizz'], // -> food
    ['caff', 'bar'], // -> coffee
    ['benzin', 'carbur', 'diesel'], // -> fuel
    ['auto', 'macchin', 'assicuraz', 'bollo', 'telepass'], // -> car
    ['mutuo', 'affitto', 'alloggio', 'casa', 'condomin'], // -> home
    ['bolletta', 'bollett', 'luce', 'gas', 'energia'], // -> power
    ['acqua'], // -> water
    ['internet', 'fibra', 'wifi'], // -> wifi
    ['telefon', 'cellular'], // -> phone
    ['medic', 'dentist', 'salute', 'visita'], // -> health
    ['farmac'], // -> pharmacy
    ['gatt', 'cane', 'veterin', 'animal'], // -> pets
    ['scuol', 'univers', 'corso', 'libri'], // -> school
    ['palestr', 'sport'], // -> sport
    ['cinema', 'film', 'svago', 'tempo libero'], // -> movie
    ['abbigli', 'vestit', 'scarpe'], // -> clothes
    ['regal'], // -> gift
    ['vacanz', 'viagg'], // -> flight
    ['risparm', 'investim', 'fondo', 'accanton'], // -> savings
    ['prelievi', 'contanti'], // -> atm
    ['carta di credito', 'pagament'], // -> card
    ['stipendio', 'paga', 'lavoro'], // -> work
    ['inps', 'tasse', 'imu', 'tari', 'imposte'], // -> bill
    ['abbonament', 'sky', 'netflix'], // -> subscription
  ];
  const keys = [
    'cart',
    'food',
    'coffee',
    'fuel',
    'car',
    'home',
    'power',
    'water',
    'wifi',
    'phone',
    'health',
    'pharmacy',
    'pets',
    'school',
    'sport',
    'movie',
    'clothes',
    'gift',
    'flight',
    'savings',
    'atm',
    'card',
    'work',
    'bill',
    'subscription',
  ];
  for (var i = 0; i < rules.length; i++) {
    if (rules[i].any(n.contains)) return keys[i];
  }
  return null;
}

/// Ogni categoria ha sempre un'icona: quella scelta, o dedotta dal nome, o una generica.
IconData? categoryIconData(Category? c) {
  if (c == null) return null;
  final key = c.icon ?? guessIconKey(c.name, c.kind);
  final base =
      (key == null ? null : categoryIconChoices[key]) ??
      (c.kind == 'income' ? Icons.payments_outlined : Icons.sell_outlined);
  return ic(base);
}

/// Le emoji si salvano come "e:🛒" nello stesso campo dell'icona.
String? emojiOf(Category? c) => (c?.icon != null && c!.icon!.startsWith('e:'))
    ? c.icon!.substring(2)
    : null;

/// Emoji proposte per le categorie (si può anche scrivere o incollare qualsiasi altra).
const categoryEmojiChoices = [
  '🛒',
  '🍕',
  '🍔',
  '🍝',
  '🥗',
  '🍎',
  '🥖',
  '🍷',
  '☕',
  '🍺',
  '🍰',
  '🛍️',
  '⛽',
  '🚗',
  '🚌',
  '🚆',
  '✈️',
  '🚲',
  '🛵',
  '🅿️',
  '🔧',
  '🛞',
  '🏠',
  '🛋️',
  '💡',
  '🔥',
  '💧',
  '📶',
  '📱',
  '💻',
  '📺',
  '🎮',
  '🎬',
  '🎵',
  '📚',
  '🎓',
  '🏥',
  '💊',
  '🦷',
  '👓',
  '💇',
  '💅',
  '🏋️',
  '⚽',
  '🏖️',
  '🏨',
  '🎁',
  '🎉',
  '👶',
  '🐶',
  '🐱',
  '🌳',
  '👕',
  '👟',
  '💍',
  '🧾',
  '🏦',
  '💳',
  '💶',
  '💰',
  '🪙',
  '📈',
  '🐷',
  '🛡️',
  '📄',
  '🏛️',
  '🧹',
  '🔑',
  '💼',
  '🧑‍💼',
  '🎯',
  '❤️',
];

/// Disegno della categoria: emoji a colori se scelta, altrimenti l'icona.
Widget categoryGlyph(Category? c, {required Color color, double size = 24}) {
  final e = emojiOf(c);
  if (e != null) {
    return Text(
      e,
      style: TextStyle(
        fontSize: size * .9,
        height: 1,
        fontFamilyFallback: const ['Noto Color Emoji', 'Apple Color Emoji'],
      ),
    );
  }
  return Icon(categoryIconData(c), color: color, size: size);
}

/// Icona colorata + nome, per elenchi a discesa e righe.
Widget categoryLabel(BuildContext context, Category c, {TextStyle? style}) {
  final color = categoryColor(c) ?? Theme.of(context).colorScheme.primary;
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      categoryGlyph(c, size: 20, color: color),
      const SizedBox(width: 10),
      Flexible(
        child: Text(c.name, overflow: TextOverflow.ellipsis, style: style),
      ),
    ],
  );
}

Color? categoryColor(Category? c) => c?.color == null ? null : Color(c!.color!);
