import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/app_constants.dart';

class CustomTextField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final bool obscureText;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final int? maxLines;
  final int? minLines;
  final bool enabled;
  final Function(String)? onChanged;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final Function(String)? onSubmitted;
  final List<TextInputFormatter>? inputFormatters;
  final bool showCharacterCount;
  final int? maxLength;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.prefixIcon,
    this.suffixIcon,
    this.maxLines = 1,
    this.minLines,
    this.enabled = true,
    this.onChanged,
    this.focusNode,
    this.textInputAction,
    this.onSubmitted,
    this.inputFormatters,
    this.showCharacterCount = false,
    this.maxLength,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField>
    with SingleTickerProviderStateMixin {
  String? _errorText;
  bool _isTouched = false;
  bool _isFocused = false;
  late AnimationController _animationController;
  late Animation<double> _focusAnimation;
  late FocusNode _effectiveFocusNode;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppConstants.shortAnimationDuration,
      vsync: this,
    );
    _focusAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _effectiveFocusNode = widget.focusNode ?? FocusNode();
    _effectiveFocusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _animationController.dispose();
    if (widget.focusNode == null) {
      _effectiveFocusNode.dispose();
    } else {
      _effectiveFocusNode.removeListener(_onFocusChanged);
    }
    super.dispose();
  }

  void _onFocusChanged() {
    setState(() {
      _isFocused = _effectiveFocusNode.hasFocus;
    });

    if (_isFocused) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  void _validateField(String? value) {
    if (widget.validator != null) {
      setState(() {
        _errorText = widget.validator!(value);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final hasError = _errorText != null && _isTouched;

    // Dynamic colors based on state
    Color getBorderColor() {
      if (!widget.enabled) {
        return theme.colorScheme.outline.withOpacity(0.3);
      }
      if (hasError) {
        return AppConstants.errorColor;
      }
      if (_isFocused) {
        return theme.colorScheme.primary;
      }
      return AppConstants.getBorderColor(context);
    }

    Color getFillColor() {
      if (!widget.enabled) {
        return theme.colorScheme.surfaceContainerHighest.withOpacity(0.3);
      }
      return isDark ? AppConstants.darkCard : AppConstants.lightSurface;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Animated label
        AnimatedBuilder(
          animation: _focusAnimation,
          builder: (context, child) {
            return Row(
              children: [
                AnimatedDefaultTextStyle(
                  duration: AppConstants.shortAnimationDuration,
                  style: theme.textTheme.labelMedium!.copyWith(
                    fontWeight: FontWeight.w600,
                    color: _isFocused
                        ? theme.colorScheme.primary
                        : hasError
                            ? AppConstants.errorColor
                            : AppConstants.getTextSecondaryColor(context),
                    letterSpacing: 0.3,
                  ),
                  child: Text(widget.label),
                ),
                if (hasError) ...[
                  const SizedBox(width: 8),
                  AnimatedOpacity(
                    duration: AppConstants.shortAnimationDuration,
                    opacity: hasError ? 1.0 : 0.0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppConstants.errorColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        _errorText!,
                        style: theme.textTheme.bodySmall!.copyWith(
                          color: AppConstants.errorColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        ),

        const SizedBox(height: 8),

        // Text field with enhanced styling
        AnimatedContainer(
          duration: AppConstants.shortAnimationDuration,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
            boxShadow: _isFocused && !hasError
                ? [
                    BoxShadow(
                      color: theme.colorScheme.primary.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : hasError
                    ? [
                        BoxShadow(
                          color: AppConstants.errorColor.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
          ),
          child: TextFormField(
            controller: widget.controller,
            obscureText: widget.obscureText,
            keyboardType: widget.keyboardType,
            validator: widget.validator,
            maxLines: widget.maxLines,
            minLines: widget.minLines,
            enabled: widget.enabled,
            focusNode: _effectiveFocusNode,
            textInputAction: widget.textInputAction,
            onFieldSubmitted: widget.onSubmitted,
            inputFormatters: widget.inputFormatters,
            maxLength: widget.maxLength,
            style: theme.textTheme.bodyMedium!.copyWith(
              color: widget.enabled
                  ? AppConstants.getTextColor(context)
                  : AppConstants.getTextSecondaryColor(context),
              fontWeight: FontWeight.w500,
            ),
            cursorColor: theme.colorScheme.primary,
            onChanged: (value) {
              if (!_isTouched) {
                setState(() => _isTouched = true);
              }
              _validateField(value);
              widget.onChanged?.call(value);
            },
            onTap: () {
              if (!_isTouched) {
                setState(() => _isTouched = true);
              }
            },
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: theme.textTheme.bodyMedium!.copyWith(
                color: AppConstants.getTextSecondaryColor(context)
                    .withOpacity(0.6),
              ),
              prefixIcon: widget.prefixIcon != null
                  ? IconTheme(
                      data: IconThemeData(
                        color: _isFocused
                            ? theme.colorScheme.primary
                            : hasError
                                ? AppConstants.errorColor
                                : AppConstants.getTextSecondaryColor(context),
                        size: 20,
                      ),
                      child: widget.prefixIcon!,
                    )
                  : null,
              suffixIcon: widget.suffixIcon != null
                  ? IconTheme(
                      data: IconThemeData(
                        color: _isFocused
                            ? theme.colorScheme.primary
                            : hasError
                                ? AppConstants.errorColor
                                : AppConstants.getTextSecondaryColor(context),
                        size: 20,
                      ),
                      child: widget.suffixIcon!,
                    )
                  : null,
              filled: true,
              fillColor: getFillColor(),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
                borderSide: BorderSide(color: getBorderColor()),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
                borderSide: BorderSide(color: getBorderColor()),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
                borderSide: BorderSide(color: getBorderColor(), width: 2),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
                borderSide:
                    const BorderSide(color: AppConstants.errorColor, width: 2),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
                borderSide:
                    const BorderSide(color: AppConstants.errorColor, width: 2),
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
                borderSide: BorderSide(
                  color: theme.colorScheme.outline.withOpacity(0.3),
                ),
              ),
              errorStyle: const TextStyle(height: 0),
              counterStyle: widget.showCharacterCount
                  ? theme.textTheme.bodySmall!.copyWith(
                      color: AppConstants.getTextSecondaryColor(context)
                          .withOpacity(0.7),
                    )
                  : const TextStyle(height: 0),
              contentPadding: EdgeInsets.symmetric(
                horizontal: AppConstants.paddingMedium,
                vertical: widget.maxLines == 1
                    ? AppConstants.paddingMedium
                    : AppConstants.paddingLarge,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
