import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:my_school/theme/app_styles.dart';

enum InputType {
  text,
  number,
  password,
  email,
  phone,
}

class Input extends StatefulWidget {
  final String? label;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final InputType type;
  final Widget? prefix;
  final Widget? suffix;
  final String? hint;
  final bool readOnly;
  final FocusNode? focusNode;
  final VoidCallback? onTap;

  const Input({
    super.key,
    this.hint,
    this.label,
    this.prefix,
    this.suffix,
    this.validator,
    this.controller,
    this.type = InputType.text,
    this.readOnly = false,
    this.focusNode,
    this.onTap,
  });

  @override
  State<Input> createState() => _InputState();
}

class _InputState extends State<Input> {
  bool _obscure = true;
  final GlobalKey<FormFieldState> fieldKey = GlobalKey<FormFieldState>();

  late FocusNode _focusNode;
  bool _isExternalFocusNode = false;

  @override
  void initState() {
    super.initState();
    _obscure = widget.type == InputType.password;

    // Use external focusNode if provided, otherwise create one
    if (widget.focusNode != null) {
      _focusNode = widget.focusNode!;
      _isExternalFocusNode = true;
    } else {
      _focusNode = FocusNode();
    }

    _focusNode.addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    if (!_focusNode.hasFocus) {
      fieldKey.currentState?.validate(); // Validate on blur
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    if (!_isExternalFocusNode) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  void toggleObscure() => setState(() => _obscure = !_obscure);

  @override
  Widget build(BuildContext context) {
    final bool isPassword = widget.type == InputType.password;
    final Icon eyeIcon = Icon(_obscure ? Icons.visibility_off : Icons.visibility);
    final Widget? suffix = widget.suffix ?? (isPassword ? IconButton(icon: eyeIcon, onPressed: toggleObscure) : null);

    // keyboard type
    TextInputType keyboardType = TextInputType.text;
    if (widget.type == InputType.email) keyboardType = TextInputType.emailAddress;
    if (widget.type == InputType.number) keyboardType = TextInputType.number;
    if (widget.type == InputType.phone) keyboardType = TextInputType.phone;

    final decoration = AppStyles.input(label: widget.label, hint: widget.hint, prefix: widget.prefix, suffix: suffix);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: TextFormField(
        key: fieldKey,
        controller: widget.controller,
        validator: widget.validator,
        keyboardType: keyboardType,
        readOnly: widget.readOnly,
        decoration: decoration,
        obscureText: _obscure,
        onTap: widget.onTap,
        focusNode: _focusNode,
        onEditingComplete: () => fieldKey.currentState?.validate(),
      ),
    );
  }
}

/* 

// ✅ Usage Examples

Input(label: "Email",  hint: "example@mail.com",  controller: emailController,  type: InputType.email)

Input(label: "Password",  controller: passwordController,  type: InputType.password)

Input(label: "Date of Birth",  readOnly: true,  onTap: openDatePicker,  controller: dobController,  prefix: Icon(Icons.calendar_today))

*/
