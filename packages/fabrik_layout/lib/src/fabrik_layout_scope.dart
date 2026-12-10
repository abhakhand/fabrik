import 'package:flutter/widgets.dart';

import 'fabrik_layout_data.dart';

/// Provides [FabrikLayoutData] to the subtree. Inserted by `FabrikLayout`;
/// read it with `context.layout`.
class FabrikLayoutScope extends InheritedWidget {
  /// The layout data for this subtree.
  final FabrikLayoutData data;

  const FabrikLayoutScope({
    required this.data,
    required super.child,
    super.key,
  });

  @override
  bool updateShouldNotify(FabrikLayoutScope oldWidget) {
    return data != oldWidget.data;
  }
}
