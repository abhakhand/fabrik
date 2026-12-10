import 'dart:async';
import 'dart:ui';

import 'package:fabrik_snackbar/src/snackbar/fabrik_snackbar_defaults.dart';
// Kept until the material_ui migration; see AGENTS.md.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'fabrik_snackbar_config.dart';

/// Internal widget used by [FabrikSnackbar] to render the snackbar UI.
///
/// Handles animation, positioning, dismiss behavior, and styling.
class FabrikSnackbarWidget extends StatefulWidget {
  const FabrikSnackbarWidget({
    super.key,
    required this.config,
    required this.onDismissed,
  });

  /// The configuration for how the snackbar should appear.
  final FabrikSnackbarConfig config;

  /// Callback triggered when the snackbar is fully dismissed.
  final VoidCallback onDismissed;

  @override
  State<FabrikSnackbarWidget> createState() => _FabrikSnackbarWidgetState();
}

class _FabrikSnackbarWidgetState extends State<FabrikSnackbarWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slideAnimation;
  late final Key _dismissibleKey;
  Timer? _dismissTimer;

  /// Guards against a second dismissal starting once one is underway, which
  /// happens when the auto-dismiss timer fires just as the user swipes.
  bool _isDismissing = false;

  /// Guards [FabrikSnackbarWidget.onDismissed] against being invoked twice,
  /// since it removes the overlay entry.
  bool _hasNotifiedDismissal = false;

  /// Determines the maxWidth based on config or screen width.
  double _resolveMaxWidth(BuildContext context) {
    return widget.config.maxWidth ??
        (MediaQuery.sizeOf(context).width > 600
            ? FabrikSnackbarDefaults.defaultMaxWidth
            : double.infinity);
  }

  @override
  void initState() {
    super.initState();

    _dismissibleKey = UniqueKey();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    final beginOffset = widget.config.position.isTop
        ? const Offset(0, -1)
        : const Offset(0, 1);

    _slideAnimation = Tween<Offset>(
      begin: beginOffset,
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.ease));

    _controller.forward();
    _startAutoDismissTimer();
  }

  /// Starts the timer for auto-dismissal.
  void _startAutoDismissTimer() {
    _dismissTimer = Timer(widget.config.duration, _dismiss);
  }

  /// Dismisses the snackbar with a slide-out animation.
  ///
  /// Used by the auto-dismiss timer, where the snackbar is still on screen and
  /// should animate away.
  void _dismiss() {
    if (_isDismissing) return;
    _isDismissing = true;

    _dismissTimer?.cancel();
    _dismissTimer = null;

    _controller.reverse().then((_) => _notifyDismissed());
  }

  /// Completes dismissal immediately, without a slide-out animation.
  ///
  /// Used by the swipe gesture: [Dismissible] has already removed the snackbar
  /// from the tree by the time its `onDismissed` fires, so running the reverse
  /// animation would just tick an invisible widget for its full duration while
  /// the overlay entry stayed mounted.
  void _dismissImmediately() {
    if (_isDismissing) return;
    _isDismissing = true;

    _dismissTimer?.cancel();
    _dismissTimer = null;

    _notifyDismissed();
  }

  /// Hands control back to [FabrikSnackbar], which removes the overlay entry.
  void _notifyDismissed() {
    if (_hasNotifiedDismissal) return;
    _hasNotifiedDismissal = true;

    widget.onDismissed();
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _dismissTimer = null;
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Widget positionedSnackbar = SafeArea(
      top: widget.config.safeArea && widget.config.position.isTop,
      bottom: widget.config.safeArea && widget.config.position.isBottom,
      child: Align(
        alignment: widget.config.position.isTop
            ? Alignment.topCenter
            : Alignment.bottomCenter,
        child: SlideTransition(
          position: _slideAnimation,
          child: Dismissible(
            key: _dismissibleKey,
            direction: widget.config.dismissDirection.isHorizontal
                ? DismissDirection.horizontal
                : widget.config.position.isTop
                ? DismissDirection.up
                : DismissDirection.down,
            onDismissed: (_) => _dismissImmediately(),
            child: Material(
              color: Colors.transparent,
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: _resolveMaxWidth(context),
                ),
                margin: widget.config.style.isFloating
                    ? widget.config.margin
                    : EdgeInsets.zero,
                padding: widget.config.padding,
                decoration: BoxDecoration(
                  color: widget.config.backgroundGradient == null
                      ? widget.config.backgroundColor
                      : null,
                  gradient: widget.config.backgroundGradient,
                  borderRadius: widget.config.style.isFloating
                      ? widget.config.borderRadius
                      : BorderRadius.zero,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: widget.config.onTap,
                      child: FabrikSnackbarRow(config: widget.config),
                    ),
                    if (widget.config.showProgressIndicator)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: FabrikSnackbarProgress(
                          duration: widget.config.duration,
                          color: widget.config.progressIndicatorColor,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    // Lift a bottom snackbar above the on-screen keyboard. SafeArea does not
    // cover this: MediaQuery.padding shrinks as the keyboard opens.
    final keyboardInset = widget.config.position.isBottom
        ? MediaQuery.viewInsetsOf(context).bottom
        : 0.0;
    final Widget snackbar = keyboardInset > 0
        ? Padding(
            padding: EdgeInsets.only(bottom: keyboardInset),
            child: positionedSnackbar,
          )
        : positionedSnackbar;

    // Wrap with a full-screen barrier when blocking background interaction.
    if (widget.config.blockBackgroundInteraction) {
      return Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {},
              child:
                  widget.config.barrierBlur > 0 ||
                      widget.config.barrierColor != null
                  ? FabrikSnackbarBackgroundBlur(
                      blur: widget.config.barrierBlur,
                      color: widget.config.barrierColor,
                    )
                  : const SizedBox.expand(),
            ),
          ),
          snackbar,
        ],
      );
    }

    return snackbar;
  }
}

/// Full-screen backdrop rendered behind the snackbar when
/// [FabrikSnackbarConfig.blockBackgroundInteraction] is enabled.
/// Applies an optional blur and/or tint color to the entire screen area.
class FabrikSnackbarBackgroundBlur extends StatelessWidget {
  const FabrikSnackbarBackgroundBlur({
    super.key,
    required this.blur,
    required this.color,
  });

  final double blur;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
      child: Container(
        color: color ?? FabrikSnackbarDefaults.defaultBarrierColor,
      ),
    );
  }
}

/// A thin bar that empties over [duration], shown when
/// [FabrikSnackbarConfig.showProgressIndicator] is true.
class FabrikSnackbarProgress extends StatelessWidget {
  const FabrikSnackbarProgress({
    super.key,
    required this.duration,
    required this.color,
  });

  /// How long the bar takes to empty: the snackbar's display duration.
  final Duration duration;

  /// Bar color. Defaults to white.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final barColor = color ?? Colors.white;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1, end: 0),
      duration: duration,
      builder: (context, value, _) => LinearProgressIndicator(
        value: value,
        minHeight: 2,
        color: barColor,
        backgroundColor: barColor.withAlpha(60),
        borderRadius: BorderRadius.circular(1),
      ),
    );
  }
}

/// Main layout row of the snackbar containing icon, content, and action.
class FabrikSnackbarRow extends StatelessWidget {
  const FabrikSnackbarRow({super.key, required this.config});

  final FabrikSnackbarConfig config;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: true,
      label: _buildSemanticLabel(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (config.icon != null)
            Padding(
              padding: const EdgeInsets.only(right: 12.0),
              child: config.icon!,
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              spacing: 2,
              children: [
                if (config.richTitle != null)
                  RichText(text: config.richTitle!)
                else if (config.titleText != null)
                  config.titleText!
                else if (config.title != null)
                  Text(
                    config.title!,
                    style:
                        config.titleStyle ??
                        FabrikSnackbarDefaults.defaultTitleStyle,
                  ),
                if (config.richMessage != null)
                  RichText(text: config.richMessage!)
                else if (config.messageText != null)
                  config.messageText!
                else if (config.message != null)
                  Text(
                    config.message!,
                    style:
                        config.messageStyle ??
                        FabrikSnackbarDefaults.defaultMessageStyle,
                  ),
              ],
            ),
          ),
          if (config.actionButton != null) ...[
            const SizedBox(width: 8.0),
            config.actionButton!,
          ],
        ],
      ),
    );
  }

  /// Builds a semantic label for accessibility from the title and message content.
  String _buildSemanticLabel() {
    final buffer = StringBuffer();

    // Get title text from various sources
    if (config.richTitle != null) {
      buffer.write(_extractTextFromInlineSpan(config.richTitle!));
    } else if (config.title != null) {
      buffer.write(config.title!);
    }

    // Add separator if we have both title and message
    if (buffer.isNotEmpty && _hasMessageContent()) {
      buffer.write('. ');
    }

    // Get message text from various sources
    if (config.richMessage != null) {
      buffer.write(_extractTextFromInlineSpan(config.richMessage!));
    } else if (config.message != null) {
      buffer.write(config.message!);
    }

    return buffer.toString();
  }

  /// Checks if there is any message content to display.
  bool _hasMessageContent() {
    return config.richMessage != null ||
        config.messageText != null ||
        config.message != null;
  }

  /// Extracts plain text from an InlineSpan for accessibility purposes.
  String _extractTextFromInlineSpan(InlineSpan span) {
    final buffer = StringBuffer();
    span.visitChildren((child) {
      if (child is TextSpan) {
        if (child.text != null) {
          buffer.write(child.text);
        }
      }
      return true;
    });
    return buffer.toString();
  }
}
