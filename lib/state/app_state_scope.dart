import 'package:flutter/material.dart';
import '../state/app_state.dart';

/// App State Scope untuk mengakses AppState di seluruh widget tree
class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState notifier,
    required Widget child,
  }) : super(notifier: notifier, child: child);

  /// Mendapatkan AppState dan berlangganan perubahan (untuk build)
  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'No AppStateScope found in context');
    return scope!.notifier!;
  }

  /// Mendapatkan AppState TANPA mendaftarkan rebuild (untuk onPressed/callbacks)
  static AppState read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'No AppStateScope found in context');
    return scope!.notifier!;
  }
}
