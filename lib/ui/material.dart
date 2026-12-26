// Single re-export point for Flutter's Material library.
//
// Flutter 3.47+ marks `package:flutter/material.dart` as deprecated in favour
// of the separate `material_ui` package. The app uses its own design system
// (lib/core/theme + lib/ui/components) on top of a few Material primitives,
// so the import is centralised here and every file imports this instead.
// ignore: deprecated_member_use
export 'package:flutter/material.dart';
