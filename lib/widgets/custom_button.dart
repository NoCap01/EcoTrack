import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import '../constants/app_constants.dart';

enum ButtonType { primary, secondary, outline, text, gradient }

class CustomButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed; // ✅ FIXED: Made nullable
  final ButtonType type;
  final bool isLoading;
  final bool isFullWidth;
  final double? width;
  final double? height;
  final IconData? icon;
  final double? fontSize;
  final EdgeInsets? padding;
  final bool hapticFeedback;
  final BorderRadius? borderRadius;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed, // ✅ FIXED: Made optional instead of required
    this.type = ButtonType.primary,
    this.isLoading = false,
    this.isFullWidth = true,
    this.width,
    this.height,
    this.icon,
    this.fontSize,
    this.padding,
    this.hapticFeedback = true,
    this.borderRadius,
  });

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _opacityAnimation = Tween<double>(begin: 1.0, end: 0.8).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (!widget.isLoading && widget.onPressed != null) {
      // ✅ FIXED: Added null check
      setState(() => _isPressed = true);
      _animationController.forward();
    }
  }

  void _handleTapUp(TapUpDetails details) {
    if (!widget.isLoading && widget.onPressed != null) {
      // ✅ FIXED: Added null check
      setState(() => _isPressed = false);
      _animationController.reverse();
    }
  }

  void _handleTapCancel() {
    if (!widget.isLoading && widget.onPressed != null) {
      // ✅ FIXED: Added null check
      setState(() => _isPressed = false);
      _animationController.reverse();
    }
  }

  void _handleTap() {
    if (!widget.isLoading && widget.onPressed != null) {
      // ✅ FIXED: Added null check
      if (widget.hapticFeedback) {
        HapticFeedback.lightImpact();
      }
      widget
          .onPressed!(); // ✅ FIXED: Added null assertion since we checked above
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Button style based on type
    Widget buildButton() {
      switch (widget.type) {
        case ButtonType.primary:
          return _buildElevatedButton(
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: isDark ? AppConstants.darkSurface : Colors.white,
            elevation: 2,
          );
        case ButtonType.secondary:
          return _buildElevatedButton(
            backgroundColor: theme.colorScheme.secondary,
            foregroundColor: isDark ? AppConstants.darkSurface : Colors.white,
            elevation: 2,
          );
        case ButtonType.gradient:
          return _buildGradientButton();
        case ButtonType.outline:
          return _buildOutlinedButton();
        case ButtonType.text:
          return _buildTextButton();
      }
    }

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Opacity(
            opacity: _opacityAnimation.value,
            child: SizedBox(
              width: widget.isFullWidth ? double.infinity : widget.width,
              height: widget.height ?? AppConstants.buttonHeight,
              child: buildButton(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildElevatedButton({
    required Color backgroundColor,
    required Color foregroundColor,
    required double elevation,
  }) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      onTap: _handleTap,
      child: Container(
        decoration: BoxDecoration(
          color: widget.isLoading ||
                  widget.onPressed == null // ✅ FIXED: Check for null onPressed
              ? backgroundColor.withOpacity(0.6)
              : backgroundColor,
          borderRadius: widget.borderRadius ??
              BorderRadius.circular(AppConstants.radiusMedium),
          boxShadow: widget.isLoading ||
                  widget.onPressed == null // ✅ FIXED: Check for null onPressed
              ? null
              : [
                  BoxShadow(
                    color: backgroundColor.withOpacity(0.3),
                    blurRadius: elevation * 2,
                    offset: Offset(0, elevation),
                  ),
                ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: widget.borderRadius ??
                BorderRadius.circular(AppConstants.radiusMedium),
            onTap: (widget.isLoading || widget.onPressed == null)
                ? null
                : _handleTap, // ✅ FIXED: Check for null onPressed
            child: Container(
              padding: widget.padding ??
                  const EdgeInsets.symmetric(
                    horizontal: AppConstants.paddingLarge,
                    vertical: AppConstants.paddingMedium,
                  ),
              child: _buildButtonContent(foregroundColor),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGradientButton() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      onTap: _handleTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: widget.isLoading ||
                  widget.onPressed == null // ✅ FIXED: Check for null onPressed
              ? null
              : LinearGradient(
                  colors: AppConstants.getPrimaryGradient(context),
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
          color: widget.isLoading ||
                  widget.onPressed == null // ✅ FIXED: Check for null onPressed
              ? theme.colorScheme.primary.withOpacity(0.6)
              : null,
          borderRadius: widget.borderRadius ??
              BorderRadius.circular(AppConstants.radiusMedium),
          boxShadow: widget.isLoading ||
                  widget.onPressed == null // ✅ FIXED: Check for null onPressed
              ? null
              : [
                  BoxShadow(
                    color: theme.colorScheme.primary.withOpacity(0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: widget.borderRadius ??
                BorderRadius.circular(AppConstants.radiusMedium),
            onTap: (widget.isLoading || widget.onPressed == null)
                ? null
                : _handleTap, // ✅ FIXED: Check for null onPressed
            child: Container(
              padding: widget.padding ??
                  const EdgeInsets.symmetric(
                    horizontal: AppConstants.paddingLarge,
                    vertical: AppConstants.paddingMedium,
                  ),
              child: _buildButtonContent(
                isDark ? AppConstants.darkSurface : Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOutlinedButton() {
    final theme = Theme.of(context);

    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      onTap: _handleTap,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: widget.isLoading ||
                    widget.onPressed ==
                        null // ✅ FIXED: Check for null onPressed
                ? theme.colorScheme.primary.withOpacity(0.6)
                : theme.colorScheme.primary,
            width: 1.5,
          ),
          borderRadius: widget.borderRadius ??
              BorderRadius.circular(AppConstants.radiusMedium),
          color: _isPressed
              ? theme.colorScheme.primary.withOpacity(0.1)
              : Colors.transparent,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: widget.borderRadius ??
                BorderRadius.circular(AppConstants.radiusMedium),
            onTap: (widget.isLoading || widget.onPressed == null)
                ? null
                : _handleTap, // ✅ FIXED: Check for null onPressed
            child: Container(
              padding: widget.padding ??
                  const EdgeInsets.symmetric(
                    horizontal: AppConstants.paddingLarge,
                    vertical: AppConstants.paddingMedium,
                  ),
              child: _buildButtonContent(
                widget.isLoading ||
                        widget.onPressed ==
                            null // ✅ FIXED: Check for null onPressed
                    ? theme.colorScheme.primary.withOpacity(0.6)
                    : theme.colorScheme.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextButton() {
    final theme = Theme.of(context);

    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      onTap: _handleTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: widget.borderRadius ??
              BorderRadius.circular(AppConstants.radiusMedium),
          color: _isPressed
              ? theme.colorScheme.primary.withOpacity(0.1)
              : Colors.transparent,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: widget.borderRadius ??
                BorderRadius.circular(AppConstants.radiusMedium),
            onTap: (widget.isLoading || widget.onPressed == null)
                ? null
                : _handleTap, // ✅ FIXED: Check for null onPressed
            child: Container(
              padding: widget.padding ??
                  const EdgeInsets.symmetric(
                    horizontal: AppConstants.paddingMedium,
                    vertical: AppConstants.paddingSmall,
                  ),
              child: _buildButtonContent(
                widget.isLoading ||
                        widget.onPressed ==
                            null // ✅ FIXED: Check for null onPressed
                    ? theme.colorScheme.primary.withOpacity(0.6)
                    : theme.colorScheme.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildButtonContent(Color textColor) {
    if (widget.isLoading) {
      return _buildLoadingAnimation(textColor);
    }

    if (widget.icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            widget.icon,
            size: 20,
            color: textColor,
          ),
          const SizedBox(width: 12),
          Text(
            widget.text,
            style: TextStyle(
              fontSize: widget.fontSize ?? 16,
              fontWeight: FontWeight.w600,
              color: textColor,
              letterSpacing: 0.5,
            ),
          ),
        ],
      );
    }

    return Text(
      widget.text,
      style: TextStyle(
        fontSize: widget.fontSize ?? 16,
        fontWeight: FontWeight.w600,
        color: textColor,
        letterSpacing: 0.5,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildLoadingAnimation(Color color) {
    // Use different animations based on button type for variety
    switch (widget.type) {
      case ButtonType.primary:
      case ButtonType.secondary:
        return LoadingAnimationWidget.threeArchedCircle(
          color: color,
          size: 20,
        );
      case ButtonType.gradient:
        return LoadingAnimationWidget.fourRotatingDots(
          color: color,
          size: 20,
        );
      case ButtonType.outline:
        return LoadingAnimationWidget.discreteCircle(
          color: color,
          size: 20,
        );
      case ButtonType.text:
        return LoadingAnimationWidget.staggeredDotsWave(
          color: color,
          size: 20,
        );
    }
  }
}
