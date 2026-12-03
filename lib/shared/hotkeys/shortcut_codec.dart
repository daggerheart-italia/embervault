import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// (De)serializes a [SingleActivator] to a JSON-friendly map so it can live
/// in [LocalSettingsStore] (a flat JSON file) alongside other settings.
Map<String, dynamic> encodeActivator(SingleActivator activator) => {
  'keyId': activator.trigger.keyId,
  'control': activator.control,
  'shift': activator.shift,
  'alt': activator.alt,
  'meta': activator.meta,
};

/// Returns `null` for anything that doesn't look like a valid encoded
/// activator (corrupt/foreign settings.json content) rather than throwing —
/// callers fall back to the shortcut's default in that case.
SingleActivator? decodeActivator(Map<String, dynamic> json) {
  final keyId = json['keyId'];
  if (keyId is! int) return null;
  final key = LogicalKeyboardKey.findKeyByKeyId(keyId);
  if (key == null) return null;
  return SingleActivator(
    key,
    control: json['control'] == true,
    shift: json['shift'] == true,
    alt: json['alt'] == true,
    meta: json['meta'] == true,
  );
}

/// `SingleActivator` doesn't override `==`/`hashCode` (confirmed against the
/// Flutter SDK source — only `KeySet` does), so two structurally identical
/// activators built separately (e.g. one just decoded from settings, one
/// freshly captured from the rebind dialog) are never `==`. Conflict
/// detection needs this instead of the built-in operator.
bool activatorsMatch(SingleActivator a, SingleActivator b) =>
    a.trigger == b.trigger &&
    a.control == b.control &&
    a.shift == b.shift &&
    a.alt == b.alt &&
    a.meta == b.meta;

/// Human-readable label for a shortcut, e.g. "Ctrl+K" / "F11" — used in the
/// Settings > Shortcuts list and nowhere else, so it doesn't need to be
/// localized beyond the platform-conventional modifier names.
String describeActivator(SingleActivator activator) {
  if (Platform.isMacOS) {
    return [
      if (activator.control) '⌃',
      if (activator.alt) '⌥',
      if (activator.shift) '⇧',
      if (activator.meta) '⌘',
      _keyLabel(activator.trigger),
    ].join();
  }
  final parts = <String>[
    if (activator.control) 'Ctrl',
    if (activator.meta) (Platform.isLinux ? 'Super' : 'Win'),
    if (activator.alt) 'Alt',
    if (activator.shift) 'Shift',
    _keyLabel(activator.trigger),
  ];
  return parts.join('+');
}

String _keyLabel(LogicalKeyboardKey key) {
  final label = key.keyLabel;
  if (label.isNotEmpty) return label.toUpperCase();
  return key.debugName ?? key.keyId.toRadixString(16);
}
