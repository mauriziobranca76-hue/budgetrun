import 'package:flutter/material.dart';

/// Stili disponibili per tutte le icone dell'interfaccia: (chiave salvata, nome).
const uiIconStyles = <(String, String)>[
  ('outline', 'Contorno'),
  ('filled', 'Pieno'),
  ('thin', 'Sottile'),
  ('light', 'Leggero'),
  ('regular', 'Linea'),
  ('bold', 'Spesso'),
  ('fill', 'Solido'),
];

/// Stile attivo (impostato da `main.dart` quando cambia la scelta).
int activeUiIconStyle = 0;

int uiIconStyleIndex(String? id) {
  final i = uiIconStyles.indexWhere((e) => e.$1 == id);
  return i < 0 ? 0 : i;
}

/// Restituisce l'icona nello stile scelto (se non c'è una variante, resta quella data).
IconData ic(IconData base) => _variants[base]?[activeUiIconStyle] ?? base;

/// Dato un'icona qualsiasi, la sua versione in uno stile preciso (per le anteprime).
IconData icAs(IconData base, int style) => _variants[base]?[style] ?? base;

final _variants = <IconData, List<IconData>>{
  Icons.sell_outlined: [
    Icons.sell_outlined,
    Icons.sell,
    const IconData(
      0xe478,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe478,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe478,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe478,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe478,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.download: [
    Icons.download_outlined,
    Icons.download,
    const IconData(
      0xe20c,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe20c,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe20c,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe20c,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe20c,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.system_update: [
    Icons.system_update_outlined,
    Icons.system_update,
    const IconData(
      0xe20c,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe20c,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe20c,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe20c,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe20c,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.info: [
    Icons.info_outline,
    Icons.info,
    const IconData(
      0xe2ce,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe2ce,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe2ce,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe2ce,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe2ce,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.refresh: [
    Icons.refresh_outlined,
    Icons.refresh,
    const IconData(
      0xe094,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe094,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe094,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe094,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe094,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.home: [
    Icons.home_outlined,
    Icons.home,
    const IconData(
      0xe2c2,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe2c2,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe2c2,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe2c2,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe2c2,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.shopping_cart: [
    Icons.shopping_cart_outlined,
    Icons.shopping_cart,
    const IconData(
      0xe41e,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe41e,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe41e,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe41e,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe41e,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.settings: [
    Icons.settings_outlined,
    Icons.settings,
    const IconData(
      0xe270,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe270,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe270,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe270,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe270,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.favorite: [
    Icons.favorite_border,
    Icons.favorite,
    const IconData(
      0xe2a8,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe2a8,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe2a8,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe2a8,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe2a8,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.account_balance: [
    Icons.account_balance_outlined,
    Icons.account_balance,
    const IconData(
      0xe0b4,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe0b4,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe0b4,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe0b4,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe0b4,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.account_balance_outlined: [
    Icons.account_balance_outlined,
    Icons.account_balance,
    const IconData(
      0xe0b4,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe0b4,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe0b4,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe0b4,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe0b4,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.account_balance_wallet_outlined: [
    Icons.account_balance_wallet_outlined,
    Icons.account_balance_wallet,
    const IconData(
      0xe68a,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe68a,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe68a,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe68a,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe68a,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.add: [
    Icons.add_outlined,
    Icons.add,
    const IconData(
      0xe3d4,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe3d4,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe3d4,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe3d4,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe3d4,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.arrow_drop_down: [
    Icons.arrow_drop_down_outlined,
    Icons.arrow_drop_down,
    const IconData(
      0xe136,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe136,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe136,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe136,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe136,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.atm_outlined: [
    Icons.atm_outlined,
    Icons.atm,
    const IconData(
      0xe588,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe588,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe588,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe588,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe588,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.auto_fix_high: [
    Icons.auto_fix_high_outlined,
    Icons.auto_fix_high,
    const IconData(
      0xe6b6,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe6b6,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe6b6,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe6b6,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe6b6,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.block: [
    Icons.block_outlined,
    Icons.block,
    const IconData(
      0xe3de,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe3de,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe3de,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe3de,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe3de,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.bolt_outlined: [
    Icons.bolt_outlined,
    Icons.bolt,
    const IconData(
      0xe2de,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe2de,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe2de,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe2de,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe2de,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.brightness_auto: [
    Icons.brightness_auto_outlined,
    Icons.brightness_auto,
    const IconData(
      0xe18c,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe18c,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe18c,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe18c,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe18c,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.build_outlined: [
    Icons.build_outlined,
    Icons.build,
    const IconData(
      0xe5d4,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe5d4,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe5d4,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe5d4,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe5d4,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.calendar_month: [
    Icons.calendar_month_outlined,
    Icons.calendar_month,
    const IconData(
      0xe10a,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe10a,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe10a,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe10a,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe10a,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.card_giftcard_outlined: [
    Icons.card_giftcard_outlined,
    Icons.card_giftcard,
    const IconData(
      0xe276,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe276,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe276,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe276,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe276,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.category_outlined: [
    Icons.category_outlined,
    Icons.category,
    const IconData(
      0xe464,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe464,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe464,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe464,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe464,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.celebration_outlined: [
    Icons.celebration_outlined,
    Icons.celebration,
    const IconData(
      0xe81a,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe81a,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe81a,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe81a,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe81a,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.check: [
    Icons.check_outlined,
    Icons.check,
    const IconData(
      0xe182,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe182,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe182,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe182,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe182,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.check_circle_outline: [
    Icons.check_circle_outlined,
    Icons.check_circle,
    const IconData(
      0xe184,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe184,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe184,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe184,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe184,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.checkroom_outlined: [
    Icons.checkroom_outlined,
    Icons.checkroom,
    const IconData(
      0xe670,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe670,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe670,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe670,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe670,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.chevron_left: [
    Icons.chevron_left_outlined,
    Icons.chevron_left,
    const IconData(
      0xe138,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe138,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe138,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe138,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe138,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.chevron_right: [
    Icons.chevron_right_outlined,
    Icons.chevron_right,
    const IconData(
      0xe13a,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe13a,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe13a,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe13a,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe13a,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.child_care_outlined: [
    Icons.child_care_outlined,
    Icons.child_care,
    const IconData(
      0xe774,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe774,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe774,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe774,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe774,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.close: [
    Icons.close_outlined,
    Icons.close,
    const IconData(
      0xe4f6,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe4f6,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe4f6,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe4f6,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe4f6,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.cloud_done_outlined: [
    Icons.cloud_done_outlined,
    Icons.cloud_done,
    const IconData(
      0xe1b0,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe1b0,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe1b0,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe1b0,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe1b0,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.cloud_off_outlined: [
    Icons.cloud_off_outlined,
    Icons.cloud_off,
    const IconData(
      0xe1b6,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe1b6,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe1b6,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe1b6,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe1b6,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.cloud_sync_outlined: [
    Icons.cloud_sync_outlined,
    Icons.cloud_sync,
    const IconData(
      0xe1ae,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe1ae,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe1ae,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe1ae,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe1ae,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.credit_card_outlined: [
    Icons.credit_card_outlined,
    Icons.credit_card,
    const IconData(
      0xe1d2,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe1d2,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe1d2,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe1d2,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe1d2,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.dark_mode_outlined: [
    Icons.dark_mode_outlined,
    Icons.dark_mode,
    const IconData(
      0xe330,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe330,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe330,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe330,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe330,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.date_range: [
    Icons.date_range_outlined,
    Icons.date_range,
    const IconData(
      0xe108,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe108,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe108,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe108,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe108,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.delete_outline: [
    Icons.delete_outlined,
    Icons.delete,
    const IconData(
      0xe4a6,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe4a6,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe4a6,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe4a6,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe4a6,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.directions_car_outlined: [
    Icons.directions_car_outlined,
    Icons.directions_car,
    const IconData(
      0xe112,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe112,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe112,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe112,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe112,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.download_done: [
    Icons.download_done_outlined,
    Icons.download_done,
    const IconData(
      0xe186,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe186,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe186,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe186,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe186,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.edit_outlined: [
    Icons.edit_outlined,
    Icons.edit,
    const IconData(
      0xe3b4,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe3b4,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe3b4,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe3b4,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe3b4,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.event_available: [
    Icons.event_available_outlined,
    Icons.event_available,
    const IconData(
      0xe712,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe712,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe712,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe712,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe712,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.event_repeat: [
    Icons.event_repeat_outlined,
    Icons.event_repeat,
    const IconData(
      0xe3f6,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe3f6,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe3f6,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe3f6,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe3f6,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.filter_list: [
    Icons.filter_list_outlined,
    Icons.filter_list,
    const IconData(
      0xe266,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe266,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe266,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe266,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe266,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.filter_list_off: [
    Icons.filter_list_off_outlined,
    Icons.filter_list_off,
    const IconData(
      0xe26c,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe26c,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe26c,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe26c,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe26c,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.fitness_center_outlined: [
    Icons.fitness_center_outlined,
    Icons.fitness_center,
    const IconData(
      0xe0b6,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe0b6,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe0b6,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe0b6,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe0b6,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.flight_outlined: [
    Icons.flight_outlined,
    Icons.flight,
    const IconData(
      0xe002,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe002,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe002,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe002,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe002,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.home_outlined: [
    Icons.home_outlined,
    Icons.home,
    const IconData(
      0xe2c2,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe2c2,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe2c2,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe2c2,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe2c2,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.light_mode_outlined: [
    Icons.light_mode_outlined,
    Icons.light_mode,
    const IconData(
      0xe472,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe472,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe472,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe472,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe472,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.local_cafe_outlined: [
    Icons.local_cafe_outlined,
    Icons.local_cafe,
    const IconData(
      0xe1c2,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe1c2,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe1c2,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe1c2,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe1c2,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.local_gas_station_outlined: [
    Icons.local_gas_station_outlined,
    Icons.local_gas_station,
    const IconData(
      0xe768,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe768,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe768,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe768,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe768,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.local_pharmacy_outlined: [
    Icons.local_pharmacy_outlined,
    Icons.local_pharmacy,
    const IconData(
      0xe700,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe700,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe700,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe700,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe700,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.login: [
    Icons.login_outlined,
    Icons.login,
    const IconData(
      0xe428,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe428,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe428,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe428,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe428,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.logout: [
    Icons.logout_outlined,
    Icons.logout,
    const IconData(
      0xe42a,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe42a,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe42a,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe42a,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe42a,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.medical_services_outlined: [
    Icons.medical_services_outlined,
    Icons.medical_services,
    const IconData(
      0xe56e,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe56e,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe56e,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe56e,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe56e,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.menu_book_outlined: [
    Icons.menu_book_outlined,
    Icons.menu_book,
    const IconData(
      0xe0e6,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe0e6,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe0e6,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe0e6,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe0e6,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.minimize: [
    Icons.minimize_outlined,
    Icons.minimize,
    const IconData(
      0xe32a,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe32a,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe32a,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe32a,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe32a,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.more_horiz: [
    Icons.more_horiz_outlined,
    Icons.more_horiz,
    const IconData(
      0xe1fe,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe1fe,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe1fe,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe1fe,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe1fe,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.movie_outlined: [
    Icons.movie_outlined,
    Icons.movie,
    const IconData(
      0xe8c2,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe8c2,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe8c2,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe8c2,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe8c2,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.music_note_outlined: [
    Icons.music_note_outlined,
    Icons.music_note,
    const IconData(
      0xe33c,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe33c,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe33c,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe33c,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe33c,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.north_east: [
    Icons.north_east_outlined,
    Icons.north_east,
    const IconData(
      0xe092,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe092,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe092,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe092,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe092,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.payments_outlined: [
    Icons.payments_outlined,
    Icons.payments,
    const IconData(
      0xe588,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe588,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe588,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe588,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe588,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.pets_outlined: [
    Icons.pets_outlined,
    Icons.pets,
    const IconData(
      0xe648,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe648,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe648,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe648,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe648,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.pie_chart_outline: [
    Icons.pie_chart_outline,
    Icons.pie_chart,
    const IconData(
      0xe158,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe158,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe158,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe158,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe158,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.power_settings_new: [
    Icons.power_settings_new_outlined,
    Icons.power_settings_new,
    const IconData(
      0xe3da,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe3da,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe3da,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe3da,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe3da,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.receipt_long_outlined: [
    Icons.receipt_long_outlined,
    Icons.receipt_long,
    const IconData(
      0xe3ec,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe3ec,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe3ec,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe3ec,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe3ec,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.repeat: [
    Icons.repeat_outlined,
    Icons.repeat,
    const IconData(
      0xe3f6,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe3f6,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe3f6,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe3f6,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe3f6,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.restaurant_outlined: [
    Icons.restaurant_outlined,
    Icons.restaurant,
    const IconData(
      0xe262,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe262,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe262,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe262,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe262,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.savings_outlined: [
    Icons.savings_outlined,
    Icons.savings,
    const IconData(
      0xea04,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xea04,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xea04,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xea04,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xea04,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.schedule: [
    Icons.schedule_outlined,
    Icons.schedule,
    const IconData(
      0xe19a,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe19a,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe19a,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe19a,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe19a,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.school_outlined: [
    Icons.school_outlined,
    Icons.school,
    const IconData(
      0xe62c,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe62c,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe62c,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe62c,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe62c,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.search: [
    Icons.search_outlined,
    Icons.search,
    const IconData(
      0xe30c,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe30c,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe30c,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe30c,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe30c,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.security_outlined: [
    Icons.security_outlined,
    Icons.security,
    const IconData(
      0xe40c,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe40c,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe40c,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe40c,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe40c,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.settings_outlined: [
    Icons.settings_outlined,
    Icons.settings,
    const IconData(
      0xe270,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe270,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe270,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe270,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe270,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.shopping_cart_outlined: [
    Icons.shopping_cart_outlined,
    Icons.shopping_cart,
    const IconData(
      0xe41e,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe41e,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe41e,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe41e,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe41e,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.smartphone_outlined: [
    Icons.smartphone_outlined,
    Icons.smartphone,
    const IconData(
      0xe1e0,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe1e0,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe1e0,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe1e0,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe1e0,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.south_west: [
    Icons.south_west_outlined,
    Icons.south_west,
    const IconData(
      0xe040,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe040,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe040,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe040,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe040,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.spa_outlined: [
    Icons.spa_outlined,
    Icons.spa,
    const IconData(
      0xe75e,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe75e,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe75e,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe75e,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe75e,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.subscriptions_outlined: [
    Icons.subscriptions_outlined,
    Icons.subscriptions,
    const IconData(
      0xe754,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe754,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe754,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe754,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe754,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.swap_horiz: [
    Icons.swap_horiz_outlined,
    Icons.swap_horiz,
    const IconData(
      0xe0a0,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe0a0,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe0a0,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe0a0,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe0a0,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.sync: [
    Icons.sync_outlined,
    Icons.sync,
    const IconData(
      0xe094,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe094,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe094,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe094,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe094,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.train_outlined: [
    Icons.train_outlined,
    Icons.train,
    const IconData(
      0xe496,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe496,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe496,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe496,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe496,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.trending_down: [
    Icons.trending_down_outlined,
    Icons.trending_down,
    const IconData(
      0xe4ac,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe4ac,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe4ac,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe4ac,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe4ac,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.trending_up: [
    Icons.trending_up_outlined,
    Icons.trending_up,
    const IconData(
      0xe4ae,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe4ae,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe4ae,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe4ae,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe4ae,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.upload_file: [
    Icons.upload_file_outlined,
    Icons.upload_file,
    const IconData(
      0xe61e,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe61e,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe61e,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe61e,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe61e,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.view_list: [
    Icons.view_list_outlined,
    Icons.view_list,
    const IconData(
      0xe2f2,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe2f2,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe2f2,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe2f2,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe2f2,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.water_drop_outlined: [
    Icons.water_drop_outlined,
    Icons.water_drop,
    const IconData(
      0xe210,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe210,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe210,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe210,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe210,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.wifi: [
    Icons.wifi_outlined,
    Icons.wifi,
    const IconData(
      0xe4ea,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe4ea,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe4ea,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe4ea,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe4ea,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
  Icons.work_outline: [
    Icons.work_outlined,
    Icons.work,
    const IconData(
      0xe0ee,
      fontFamily: 'PhosphorThin',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe0ee,
      fontFamily: 'PhosphorLight',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe0ee,
      fontFamily: 'PhosphorRegular',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe0ee,
      fontFamily: 'PhosphorBold',
      fontPackage: 'phosphor_flutter',
    ),
    const IconData(
      0xe0ee,
      fontFamily: 'PhosphorFill',
      fontPackage: 'phosphor_flutter',
    ),
  ],
};
