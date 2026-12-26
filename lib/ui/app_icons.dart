import 'package:flutter/material.dart';

/// Stili disponibili per tutte le icone dell'interfaccia: (chiave salvata, nome).
const uiIconStyles = <(String, String)>[
  ('outline', 'Contorno'),
  ('filled', 'Pieno'),
  ('rounded', 'Arrotondato'),
  ('sharp', 'Netto'),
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
  Icons.download: [Icons.download_outlined, Icons.download, Icons.download_rounded, Icons.download_sharp],
  Icons.system_update: [Icons.system_update_outlined, Icons.system_update, Icons.system_update_rounded, Icons.system_update_sharp],
  Icons.info: [Icons.info_outline, Icons.info, Icons.info_rounded, Icons.info_sharp],
  Icons.refresh: [Icons.refresh_outlined, Icons.refresh, Icons.refresh_rounded, Icons.refresh_sharp],
  Icons.home: [Icons.home_outlined, Icons.home, Icons.home_rounded, Icons.home_sharp],
  Icons.shopping_cart: [Icons.shopping_cart_outlined, Icons.shopping_cart, Icons.shopping_cart_rounded, Icons.shopping_cart_sharp],
  Icons.settings: [Icons.settings_outlined, Icons.settings, Icons.settings_rounded, Icons.settings_sharp],
  Icons.favorite: [Icons.favorite_border, Icons.favorite, Icons.favorite_rounded, Icons.favorite_sharp],
  Icons.account_balance: [Icons.account_balance_outlined, Icons.account_balance, Icons.account_balance_rounded, Icons.account_balance_sharp],
  Icons.account_balance_outlined: [Icons.account_balance_outlined, Icons.account_balance, Icons.account_balance_rounded, Icons.account_balance_sharp],
  Icons.account_balance_wallet_outlined: [Icons.account_balance_wallet_outlined, Icons.account_balance_wallet, Icons.account_balance_wallet_rounded, Icons.account_balance_wallet_sharp],
  Icons.add: [Icons.add_outlined, Icons.add, Icons.add_rounded, Icons.add_sharp],
  Icons.arrow_drop_down: [Icons.arrow_drop_down_outlined, Icons.arrow_drop_down, Icons.arrow_drop_down_rounded, Icons.arrow_drop_down_sharp],
  Icons.atm_outlined: [Icons.atm_outlined, Icons.atm, Icons.atm_rounded, Icons.atm_sharp],
  Icons.auto_fix_high: [Icons.auto_fix_high_outlined, Icons.auto_fix_high, Icons.auto_fix_high_rounded, Icons.auto_fix_high_sharp],
  Icons.block: [Icons.block_outlined, Icons.block, Icons.block_rounded, Icons.block_sharp],
  Icons.bolt_outlined: [Icons.bolt_outlined, Icons.bolt, Icons.bolt_rounded, Icons.bolt_sharp],
  Icons.brightness_auto: [Icons.brightness_auto_outlined, Icons.brightness_auto, Icons.brightness_auto_rounded, Icons.brightness_auto_sharp],
  Icons.build_outlined: [Icons.build_outlined, Icons.build, Icons.build_rounded, Icons.build_sharp],
  Icons.calendar_month: [Icons.calendar_month_outlined, Icons.calendar_month, Icons.calendar_month_rounded, Icons.calendar_month_sharp],
  Icons.card_giftcard_outlined: [Icons.card_giftcard_outlined, Icons.card_giftcard, Icons.card_giftcard_rounded, Icons.card_giftcard_sharp],
  Icons.category_outlined: [Icons.category_outlined, Icons.category, Icons.category_rounded, Icons.category_sharp],
  Icons.celebration_outlined: [Icons.celebration_outlined, Icons.celebration, Icons.celebration_rounded, Icons.celebration_sharp],
  Icons.check: [Icons.check_outlined, Icons.check, Icons.check_rounded, Icons.check_sharp],
  Icons.check_circle_outline: [Icons.check_circle_outlined, Icons.check_circle, Icons.check_circle_rounded, Icons.check_circle_sharp],
  Icons.checkroom_outlined: [Icons.checkroom_outlined, Icons.checkroom, Icons.checkroom_rounded, Icons.checkroom_sharp],
  Icons.chevron_left: [Icons.chevron_left_outlined, Icons.chevron_left, Icons.chevron_left_rounded, Icons.chevron_left_sharp],
  Icons.chevron_right: [Icons.chevron_right_outlined, Icons.chevron_right, Icons.chevron_right_rounded, Icons.chevron_right_sharp],
  Icons.child_care_outlined: [Icons.child_care_outlined, Icons.child_care, Icons.child_care_rounded, Icons.child_care_sharp],
  Icons.close: [Icons.close_outlined, Icons.close, Icons.close_rounded, Icons.close_sharp],
  Icons.cloud_done_outlined: [Icons.cloud_done_outlined, Icons.cloud_done, Icons.cloud_done_rounded, Icons.cloud_done_sharp],
  Icons.cloud_off_outlined: [Icons.cloud_off_outlined, Icons.cloud_off, Icons.cloud_off_rounded, Icons.cloud_off_sharp],
  Icons.cloud_sync_outlined: [Icons.cloud_sync_outlined, Icons.cloud_sync, Icons.cloud_sync_rounded, Icons.cloud_sync_sharp],
  Icons.credit_card_outlined: [Icons.credit_card_outlined, Icons.credit_card, Icons.credit_card_rounded, Icons.credit_card_sharp],
  Icons.dark_mode_outlined: [Icons.dark_mode_outlined, Icons.dark_mode, Icons.dark_mode_rounded, Icons.dark_mode_sharp],
  Icons.date_range: [Icons.date_range_outlined, Icons.date_range, Icons.date_range_rounded, Icons.date_range_sharp],
  Icons.delete_outline: [Icons.delete_outlined, Icons.delete, Icons.delete_rounded, Icons.delete_sharp],
  Icons.directions_car_outlined: [Icons.directions_car_outlined, Icons.directions_car, Icons.directions_car_rounded, Icons.directions_car_sharp],
  Icons.download_done: [Icons.download_done_outlined, Icons.download_done, Icons.download_done_rounded, Icons.download_done_sharp],
  Icons.edit_outlined: [Icons.edit_outlined, Icons.edit, Icons.edit_rounded, Icons.edit_sharp],
  Icons.event_available: [Icons.event_available_outlined, Icons.event_available, Icons.event_available_rounded, Icons.event_available_sharp],
  Icons.event_repeat: [Icons.event_repeat_outlined, Icons.event_repeat, Icons.event_repeat_rounded, Icons.event_repeat_sharp],
  Icons.filter_list: [Icons.filter_list_outlined, Icons.filter_list, Icons.filter_list_rounded, Icons.filter_list_sharp],
  Icons.filter_list_off: [Icons.filter_list_off_outlined, Icons.filter_list_off, Icons.filter_list_off_rounded, Icons.filter_list_off_sharp],
  Icons.fitness_center_outlined: [Icons.fitness_center_outlined, Icons.fitness_center, Icons.fitness_center_rounded, Icons.fitness_center_sharp],
  Icons.flight_outlined: [Icons.flight_outlined, Icons.flight, Icons.flight_rounded, Icons.flight_sharp],
  Icons.home_outlined: [Icons.home_outlined, Icons.home, Icons.home_rounded, Icons.home_sharp],
  Icons.light_mode_outlined: [Icons.light_mode_outlined, Icons.light_mode, Icons.light_mode_rounded, Icons.light_mode_sharp],
  Icons.local_cafe_outlined: [Icons.local_cafe_outlined, Icons.local_cafe, Icons.local_cafe_rounded, Icons.local_cafe_sharp],
  Icons.local_gas_station_outlined: [Icons.local_gas_station_outlined, Icons.local_gas_station, Icons.local_gas_station_rounded, Icons.local_gas_station_sharp],
  Icons.local_pharmacy_outlined: [Icons.local_pharmacy_outlined, Icons.local_pharmacy, Icons.local_pharmacy_rounded, Icons.local_pharmacy_sharp],
  Icons.login: [Icons.login_outlined, Icons.login, Icons.login_rounded, Icons.login_sharp],
  Icons.logout: [Icons.logout_outlined, Icons.logout, Icons.logout_rounded, Icons.logout_sharp],
  Icons.medical_services_outlined: [Icons.medical_services_outlined, Icons.medical_services, Icons.medical_services_rounded, Icons.medical_services_sharp],
  Icons.menu_book_outlined: [Icons.menu_book_outlined, Icons.menu_book, Icons.menu_book_rounded, Icons.menu_book_sharp],
  Icons.minimize: [Icons.minimize_outlined, Icons.minimize, Icons.minimize_rounded, Icons.minimize_sharp],
  Icons.more_horiz: [Icons.more_horiz_outlined, Icons.more_horiz, Icons.more_horiz_rounded, Icons.more_horiz_sharp],
  Icons.movie_outlined: [Icons.movie_outlined, Icons.movie, Icons.movie_rounded, Icons.movie_sharp],
  Icons.music_note_outlined: [Icons.music_note_outlined, Icons.music_note, Icons.music_note_rounded, Icons.music_note_sharp],
  Icons.north_east: [Icons.north_east_outlined, Icons.north_east, Icons.north_east_rounded, Icons.north_east_sharp],
  Icons.payments_outlined: [Icons.payments_outlined, Icons.payments, Icons.payments_rounded, Icons.payments_sharp],
  Icons.pets_outlined: [Icons.pets_outlined, Icons.pets, Icons.pets_rounded, Icons.pets_sharp],
  Icons.pie_chart_outline: [Icons.pie_chart_outline, Icons.pie_chart, Icons.pie_chart_rounded, Icons.pie_chart_sharp],
  Icons.power_settings_new: [Icons.power_settings_new_outlined, Icons.power_settings_new, Icons.power_settings_new_rounded, Icons.power_settings_new_sharp],
  Icons.receipt_long_outlined: [Icons.receipt_long_outlined, Icons.receipt_long, Icons.receipt_long_rounded, Icons.receipt_long_sharp],
  Icons.repeat: [Icons.repeat_outlined, Icons.repeat, Icons.repeat_rounded, Icons.repeat_sharp],
  Icons.restaurant_outlined: [Icons.restaurant_outlined, Icons.restaurant, Icons.restaurant_rounded, Icons.restaurant_sharp],
  Icons.savings_outlined: [Icons.savings_outlined, Icons.savings, Icons.savings_rounded, Icons.savings_sharp],
  Icons.schedule: [Icons.schedule_outlined, Icons.schedule, Icons.schedule_rounded, Icons.schedule_sharp],
  Icons.school_outlined: [Icons.school_outlined, Icons.school, Icons.school_rounded, Icons.school_sharp],
  Icons.search: [Icons.search_outlined, Icons.search, Icons.search_rounded, Icons.search_sharp],
  Icons.security_outlined: [Icons.security_outlined, Icons.security, Icons.security_rounded, Icons.security_sharp],
  Icons.settings_outlined: [Icons.settings_outlined, Icons.settings, Icons.settings_rounded, Icons.settings_sharp],
  Icons.shopping_cart_outlined: [Icons.shopping_cart_outlined, Icons.shopping_cart, Icons.shopping_cart_rounded, Icons.shopping_cart_sharp],
  Icons.smartphone_outlined: [Icons.smartphone_outlined, Icons.smartphone, Icons.smartphone_rounded, Icons.smartphone_sharp],
  Icons.south_west: [Icons.south_west_outlined, Icons.south_west, Icons.south_west_rounded, Icons.south_west_sharp],
  Icons.spa_outlined: [Icons.spa_outlined, Icons.spa, Icons.spa_rounded, Icons.spa_sharp],
  Icons.subscriptions_outlined: [Icons.subscriptions_outlined, Icons.subscriptions, Icons.subscriptions_rounded, Icons.subscriptions_sharp],
  Icons.swap_horiz: [Icons.swap_horiz_outlined, Icons.swap_horiz, Icons.swap_horiz_rounded, Icons.swap_horiz_sharp],
  Icons.sync: [Icons.sync_outlined, Icons.sync, Icons.sync_rounded, Icons.sync_sharp],
  Icons.train_outlined: [Icons.train_outlined, Icons.train, Icons.train_rounded, Icons.train_sharp],
  Icons.trending_down: [Icons.trending_down_outlined, Icons.trending_down, Icons.trending_down_rounded, Icons.trending_down_sharp],
  Icons.trending_up: [Icons.trending_up_outlined, Icons.trending_up, Icons.trending_up_rounded, Icons.trending_up_sharp],
  Icons.upload_file: [Icons.upload_file_outlined, Icons.upload_file, Icons.upload_file_rounded, Icons.upload_file_sharp],
  Icons.view_list: [Icons.view_list_outlined, Icons.view_list, Icons.view_list_rounded, Icons.view_list_sharp],
  Icons.water_drop_outlined: [Icons.water_drop_outlined, Icons.water_drop, Icons.water_drop_rounded, Icons.water_drop_sharp],
  Icons.wifi: [Icons.wifi_outlined, Icons.wifi, Icons.wifi_rounded, Icons.wifi_sharp],
  Icons.work_outline: [Icons.work_outlined, Icons.work, Icons.work_rounded, Icons.work_sharp],
};
