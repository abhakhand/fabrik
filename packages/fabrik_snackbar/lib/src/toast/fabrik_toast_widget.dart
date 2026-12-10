import 'dart:async';
// Kept until the material_ui migration; see AGENTS.md.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'fabrik_toast_config.dart';

/// Internal widget that renders the toast UI and handles animation.
class FabrikToastWidget extends StatefulWidget {
  const FabrikToastWidget({
    super.key,
    required this.config,
    required this.onDismissed,
  });

  /// Configuration for appearance and behavior.
  final FabrikToastConfig config;

  /// Callback fired after toast is fully dismissed.
  final VoidCallback onDismissed;

  @override
  State<FabrikToastWidget> createState() => _FabrikToastWidgetState();
}

class _FabrikToastWidgetState extends State<FabrikToastWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  Timer? _dismissTimer;

  /// Guards against overlapping dismissals.
  bool _isDismissing = false;

  /// Guards [FabrikToastWidget.onDismissed] against being invoked twice, since
  /// it removes the overlay entry.
  bool _hasNotifiedDismissal = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    _controller.forward();
    _startDismissTimer();
  }

  void _startDismissTimer() {
    _dismissTimer = Timer(widget.config.duration, _dismiss);
  }

  void _dismiss() {
    if (_isDismissing) return;
    _isDismissing = true;

    _dismissTimer?.cancel();
    _dismissTimer = null;

    _controller.reverse().then((_) {
      if (_hasNotifiedDismissal) return;
      _hasNotifiedDismissal = true;
      widget.onDismissed();
    });
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _dismissTimer = null;
    _controller.dispose();
    super.dispose();
  }

  /// Maps toast position to alignment.
  Alignment _getAlignment() => switch (widget.config.position) {
    FabrikToastPosition.top => Alignment.topCenter,
    FabrikToastPosition.center => Alignment.center,
    FabrikToastPosition.bottom => Alignment.bottomCenter,
  };

  @override
  Widget build(BuildContext context) {
    // Keep a bottom toast above the on-screen keyboard.
    final keyboardInset = widget.config.position.isBottom
        ? MediaQuery.viewInsetsOf(context).bottom
        : 0.0;

    return SafeArea(
      minimum: EdgeInsets.only(bottom: keyboardInset),
      child: Align(
        alignment: _getAlignment(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: GestureDetector(
              onTap: widget.config.onTap,
              child: Semantics(
                container: true,
                liveRegion: true,
                label: widget.config.message,
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    decoration: BoxDecoration(
                      color: widget.config.backgroundColor,
                      borderRadius: widget.config.borderRadius,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 8,
                      children: [
                        if (widget.config.icon != null)
                          Icon(
                            widget.config.icon,
                            color: widget.config.iconColor,
                            size: widget.config.iconSize,
                          ),
                        // Flexible lets a long message wrap instead of
                        // overflowing the row.
                        Flexible(
                          child: Text(
                            widget.config.message,
                            style: TextStyle(
                              color: widget.config.textColor,
                              fontSize: widget.config.fontSize,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
