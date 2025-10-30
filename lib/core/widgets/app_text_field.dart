import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AppTextField extends StatefulWidget {
  final String? labelText;
  final String? hintText;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final TextInputType? keyboardType;
  final bool obscureText;
  final dynamic prefixIcon; // Can be IconData or Widget
  final dynamic suffixIcon; // Can be IconData or Widget
  final int? maxLines;
  final bool enabled;
  final bool isModern;
  final TextCapitalization textCapitalization;
  final VoidCallback? onSuffixIconTap;

  const AppTextField({
    super.key,
    this.labelText,
    this.hintText,
    this.controller,
    this.validator,
    this.onChanged,
    this.keyboardType,
    this.obscureText = false,
    this.prefixIcon,
    this.suffixIcon,
    this.maxLines = 1,
    this.enabled = true,
    this.isModern = true,
    this.textCapitalization = TextCapitalization.none,
    this.onSuffixIconTap,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _isFocused = false;
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _focusNode.addListener(() {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isModern) {
      return TextFormField(
        controller: widget.controller,
        validator: widget.validator,
        onChanged: widget.onChanged,
        keyboardType: widget.keyboardType,
        obscureText: widget.obscureText,
        maxLines: widget.maxLines,
        enabled: widget.enabled,
        decoration: AppTheme.inputDecoration(
          labelText: widget.labelText,
          hintText: widget.hintText,
          prefixIcon: widget.prefixIcon,
          suffixIcon: widget.suffixIcon,
        ),
      );
    }

    return AnimatedContainer(
      duration: AppTheme.quickDuration,
      decoration: BoxDecoration(
        color: _isFocused ? Colors.white : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _isFocused 
              ? AppTheme.primaryBlue 
              : Colors.grey.shade200,
          width: _isFocused ? 2 : 1,
        ),
        boxShadow: _isFocused ? [
          BoxShadow(
            color: AppTheme.primaryBlue.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ] : null,
      ),
      child: TextFormField(
        controller: widget.controller,
        validator: widget.validator,
        onChanged: widget.onChanged,
        keyboardType: widget.keyboardType,
        obscureText: widget.obscureText,
        maxLines: widget.maxLines,
        enabled: widget.enabled,
        focusNode: _focusNode,
        textCapitalization: widget.textCapitalization,
        style: const TextStyle(
          fontSize: 16,
          color: Colors.black87,
        ),
        decoration: InputDecoration(
          labelText: widget.labelText,
          hintText: widget.hintText,
          labelStyle: TextStyle(
            color: _isFocused ? AppTheme.primaryBlue : Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
          hintStyle: TextStyle(
            color: Colors.grey[400],
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(20),
          prefixIcon: widget.prefixIcon != null 
              ? Container(
                  margin: const EdgeInsets.all(12),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _isFocused 
                        ? AppTheme.primaryBlue.withValues(alpha: 0.1)
                        : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: widget.prefixIcon is IconData 
                      ? Icon(widget.prefixIcon, color: _isFocused ? AppTheme.primaryBlue : Colors.grey[600])
                      : widget.prefixIcon,
                )
              : null,
          suffixIcon: widget.suffixIcon != null
              ? (widget.onSuffixIconTap != null 
                  ? GestureDetector(
                      onTap: widget.onSuffixIconTap,
                      child: widget.suffixIcon is IconData 
                          ? Icon(widget.suffixIcon, color: Colors.grey[600])
                          : widget.suffixIcon,
                    )
                  : (widget.suffixIcon is IconData 
                      ? Icon(widget.suffixIcon, color: Colors.grey[600])
                      : widget.suffixIcon))
              : null,
        ),
      ),
    );
  }
}