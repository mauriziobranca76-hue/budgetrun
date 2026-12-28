import 'dart:io';
import 'dart:ui' as ui;

import 'package:dbus/dbus.dart';
import 'package:flutter/services.dart';

import 'app_theme.dart';

const _window = MethodChannel('budgetrun/window');

/// Icona nell'area di notifica (KDE, GNOME con estensione, ecc.) tramite il protocollo
/// StatusNotifierItem, senza librerie di sistema in più. Solo Linux.
class Tray {
  Tray._();
  static final Tray instance = Tray._();

  DBusClient? _client;
  _Item? _item;
  _Menu? _menu;

  bool get active => _item != null;

  /// Registra l'icona. Restituisce false se il desktop non ha un'area di notifica.
  Future<bool> start({
    required Future<void> Function() onQuit,
    required AppPalette palette,
    required String style,
  }) async {
    if (!Platform.isLinux) return false;
    try {
      final client = DBusClient.session();
      final name = 'org.kde.StatusNotifierItem-$pid-1';
      await client.requestName(name);
      _menu = _Menu(onShow: show, onQuit: onQuit);
      _item = _Item(onActivate: toggle);
      await client.registerObject(_menu!);
      await client.registerObject(_item!);
      await client.callMethod(
        destination: 'org.kde.StatusNotifierWatcher',
        path: DBusObjectPath('/StatusNotifierWatcher'),
        interface: 'org.kde.StatusNotifierWatcher',
        name: 'RegisterStatusNotifierItem',
        values: [DBusString(name)],
      );
      _client = client;
      await setIcon(palette, style);
      return true;
    } catch (_) {
      _item = null;
      _menu = null;
      await _client?.close();
      _client = null;
      return false;
    }
  }

  Future<void> show() => _window.invokeMethod('show');

  Future<void> toggle() async {
    final visible = await _window.invokeMethod<bool>('isVisible') ?? true;
    await _window.invokeMethod(visible ? 'hide' : 'show');
  }

  /// La X della finestra nasconde nell'area di notifica invece di chiudere.
  Future<void> setCloseToTray(bool on) =>
      _window.invokeMethod('setCloseToTray', on);

  /// Aggiorna il disegno mostrato nell'area di notifica (segue colore e stile scelti).
  Future<void> setIcon(AppPalette pal, String style) async {
    final item = _item;
    if (item == null) return;
    final data = await rootBundle.load(iconAsset(style, pal));
    final codec = await ui.instantiateImageCodec(
      data.buffer.asUint8List(),
      targetWidth: 64,
      targetHeight: 64,
    );
    final img = (await codec.getNextFrame()).image;
    final rgba = (await img.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    ))!.buffer.asUint8List();
    // Formato richiesto: ARGB, un byte per canale.
    final argb = Uint8List(rgba.length);
    for (var i = 0; i < rgba.length; i += 4) {
      argb[i] = rgba[i + 3];
      argb[i + 1] = rgba[i];
      argb[i + 2] = rgba[i + 1];
      argb[i + 3] = rgba[i + 2];
    }
    item.pixmap = argb;
    await item.emitSignal('org.kde.StatusNotifierItem', 'NewIcon');
  }

  Future<void> stop() async {
    await _client?.close();
    _client = null;
    _item = null;
    _menu = null;
  }
}

const _sni = 'org.kde.StatusNotifierItem';

/// L'icona vera e propria.
class _Item extends DBusObject {
  _Item({required this.onActivate})
    : super(DBusObjectPath('/StatusNotifierItem'));

  final Future<void> Function() onActivate;
  Uint8List pixmap = Uint8List(0);

  DBusValue get _pixmapValue => DBusArray(
    DBusSignature('(iiay)'),
    pixmap.isEmpty
        ? []
        : [
            DBusStruct([
              const DBusInt32(64),
              const DBusInt32(64),
              DBusArray.byte(pixmap),
            ]),
          ],
  );

  Map<String, DBusValue> get _props => {
    'Category': const DBusString('ApplicationStatus'),
    'Id': const DBusString('budgetrun'),
    'Title': const DBusString('BudgetRun'),
    'Status': const DBusString('Active'),
    'WindowId': const DBusUint32(0),
    'IconName': const DBusString(''),
    'IconPixmap': _pixmapValue,
    'OverlayIconName': const DBusString(''),
    'AttentionIconName': const DBusString(''),
    'ItemIsMenu': const DBusBoolean(false),
    'Menu': DBusObjectPath('/MenuBar'),
    'ToolTip': DBusStruct([
      const DBusString(''),
      DBusArray(DBusSignature('(iiay)'), []),
      const DBusString('BudgetRun'),
      const DBusString('Spese mensili'),
    ]),
  };

  @override
  Future<DBusMethodResponse> getProperty(String interface, String name) async {
    if (interface == _sni && _props.containsKey(name))
      return DBusGetPropertyResponse(_props[name]!);
    return DBusMethodErrorResponse.unknownProperty();
  }

  @override
  Future<DBusMethodResponse> getAllProperties(String interface) async =>
      DBusGetAllPropertiesResponse(
        interface == _sni
            ? {for (final e in _props.entries) e.key: e.value}
            : {},
      );

  @override
  Future<DBusMethodResponse> handleMethodCall(DBusMethodCall methodCall) async {
    if (methodCall.interface == _sni) {
      switch (methodCall.name) {
        case 'Activate':
          await onActivate();
          return DBusMethodSuccessResponse();
        case 'SecondaryActivate':
        case 'ContextMenu':
        case 'Scroll':
          return DBusMethodSuccessResponse();
      }
    }
    return DBusMethodErrorResponse.unknownMethod();
  }
}

const _dbm = 'com.canonical.dbusmenu';

/// Il menu dell'icona: "Mostra BudgetRun" ed "Esci".
class _Menu extends DBusObject {
  _Menu({required this.onShow, required this.onQuit})
    : super(DBusObjectPath('/MenuBar'));

  final Future<void> Function() onShow;
  final Future<void> Function() onQuit;

  Map<int, String> get _labels => const {1: 'Mostra BudgetRun', 2: 'Esci'};

  DBusValue _props(int id) => DBusDict.stringVariant(
    id == 0
        ? {'children-display': const DBusString('submenu')}
        : {
            'label': DBusString(_labels[id] ?? ''),
            'enabled': const DBusBoolean(true),
            'visible': const DBusBoolean(true),
          },
  );

  DBusValue _node(int id) => DBusStruct([
    DBusInt32(id),
    _props(id),
    DBusArray.variant(id == 0 ? [for (final c in _labels.keys) _node(c)] : []),
  ]);

  @override
  Future<DBusMethodResponse> getProperty(String interface, String name) async {
    const props = <String, DBusValue>{
      'Version': DBusUint32(3),
      'TextDirection': DBusString('ltr'),
      'Status': DBusString('normal'),
    };
    if (interface == _dbm && props.containsKey(name))
      return DBusGetPropertyResponse(props[name]!);
    return DBusMethodErrorResponse.unknownProperty();
  }

  @override
  Future<DBusMethodResponse> getAllProperties(String interface) async =>
      DBusGetAllPropertiesResponse(
        interface == _dbm
            ? {
                'Version': const DBusUint32(3),
                'TextDirection': const DBusString('ltr'),
                'Status': const DBusString('normal'),
              }
            : {},
      );

  @override
  Future<DBusMethodResponse> handleMethodCall(DBusMethodCall methodCall) async {
    if (methodCall.interface != _dbm)
      return DBusMethodErrorResponse.unknownMethod();
    switch (methodCall.name) {
      case 'GetLayout':
        return DBusMethodSuccessResponse([const DBusUint32(1), _node(0)]);
      case 'GetGroupProperties':
        return DBusMethodSuccessResponse([
          DBusArray(DBusSignature('(ia{sv})'), [
            for (final id in [0, ..._labels.keys])
              DBusStruct([DBusInt32(id), _props(id)]),
          ]),
        ]);
      case 'GetProperty':
        return DBusMethodSuccessResponse([
          DBusVariant(
            DBusString(
              _labels[(methodCall.values[0] as DBusInt32).value] ?? '',
            ),
          ),
        ]);
      case 'AboutToShow':
        return DBusMethodSuccessResponse([const DBusBoolean(false)]);
      case 'Event':
        final id = (methodCall.values[0] as DBusInt32).value;
        if ((methodCall.values[1] as DBusString).value == 'clicked') {
          if (id == 1) await onShow();
          if (id == 2) await onQuit();
        }
        return DBusMethodSuccessResponse();
    }
    return DBusMethodErrorResponse.unknownMethod();
  }
}
