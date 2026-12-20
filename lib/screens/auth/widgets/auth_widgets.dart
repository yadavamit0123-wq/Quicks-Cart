import 'package:active_ecommerce_cms_demo_app/custom/intl_phone_input.dart';
import 'package:active_ecommerce_cms_demo_app/my_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';

/// ─────────────────────────────────────────────
/// 1. Reusable InputDecoration with visible border
/// ─────────────────────────────────────────────
InputDecoration authInputDecoration({required String hintText}) {
  return InputDecoration(
    hintText: hintText,
    hintStyle: TextStyle(color: MyTheme.font_grey, fontSize: 13.sp, decoration: TextDecoration.none,),
    contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
    filled: true,
    fillColor: Colors.white,
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.r),
      borderSide: BorderSide(
        color: MyTheme.blue_grey.withOpacity(0.4),
        width: 1.2,
      ),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.r),
      borderSide: BorderSide(color: MyTheme.accent_color, width: 1.6),
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.r),
      borderSide: BorderSide(
        color: MyTheme.accent_color.withOpacity(0.4),
        width: 1.2,
      ),
    ),
  );
}

/// ─────────────────────────────────────────────
/// 2. Field Label
/// ─────────────────────────────────────────────
class AuthFieldLabel extends StatelessWidget {
  final String text;

  const AuthFieldLabel({
    super.key,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.only(bottom: 4.h),
        child: Text(
          text,
          style: TextStyle(
            color: MyTheme.accent_color,
            fontWeight: FontWeight.w600,
            fontSize: 12.sp,
          ),
        ),
      ),
    );
  }
}

/// ─────────────────────────────────────────────
/// 3. Plain Text Field (email, name, etc.)
/// ─────────────────────────────────────────────
class AuthTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final TextInputType keyboardType;
  final bool obscureText;
  final Widget? suffixIcon;

  const AuthTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      autofocus: false,
      keyboardType: keyboardType,
      obscureText: obscureText,
      smartDashesType: SmartDashesType.disabled,
      smartQuotesType: SmartQuotesType.disabled,
      enableSuggestions: false,
      autocorrect: false,
      style: TextStyle(color: MyTheme.font_grey, fontSize: 13.sp),
      decoration: authInputDecoration(hintText: hintText).copyWith(
        suffixIcon: suffixIcon,
      ),
    );
  }
}

/// ─────────────────────────────────────────────
/// 4. Password Field with eye toggle
/// ─────────────────────────────────────────────
class AuthPasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;

  const AuthPasswordField({
    super.key,
    required this.controller,
    this.hintText = "• • • • • • ",
  });

  @override
  State<AuthPasswordField> createState() => _AuthPasswordFieldState();
}

class _AuthPasswordFieldState extends State<AuthPasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return AuthTextField(
      controller: widget.controller,
      hintText: widget.hintText,
      obscureText: _obscure,
      suffixIcon: IconButton(
        icon: Icon(
          _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          color: MyTheme.accent_color,
          size: 20.sp,
        ),
        onPressed: () => setState(() => _obscure = !_obscure),
      ),
    );
  }
}

/// ─────────────────────────────────────────────
/// 5. Phone Field with border container
/// ─────────────────────────────────────────────
class AuthPhoneField extends StatefulWidget {
  final List<String?> countriesCode;
  final TextEditingController controller;
  final ValueChanged<PhoneNumber> onInputChanged;

  const AuthPhoneField({
    super.key,
    required this.countriesCode,
    required this.controller,
    required this.onInputChanged,
  });

  @override
  State<AuthPhoneField> createState() => _AuthPhoneFieldState();
}

class _AuthPhoneFieldState extends State<AuthPhoneField> {
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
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
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: _isFocused
              ? MyTheme.accent_color
              : MyTheme.blue_grey.withOpacity(0.4),
          width: _isFocused ? 1.6 : 1.2,
        ),
      ),
      child: CustomInternationalPhoneNumberInput(
        focusNode: _focusNode,
        countries: widget.countriesCode,
        onInputChanged: widget.onInputChanged,
        onInputValidated: (bool value) {},
        ignoreBlank: false,
        spaceBetweenSelectorAndTextField: 0,
        autoValidateMode: AutovalidateMode.disabled,
        selectorTextStyle: TextStyle(color: MyTheme.font_grey, fontSize: 13.sp),
        textStyle: TextStyle(color: MyTheme.font_grey, fontSize: 13.sp),
        textFieldController: widget.controller,
        formatInput: true,
        keyboardType: const TextInputType.numberWithOptions(
          signed: true,
          decimal: true,
        ),
        inputDecoration: InputDecoration(
          hintText: "01XXX XXX XXX",
          hintStyle: TextStyle(color: MyTheme.font_grey, fontSize: 13.sp),
          contentPadding: EdgeInsets.symmetric(vertical: 12.h),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
        ),
        onSaved: (PhoneNumber number) {},
        selectorConfig: const SelectorConfig(
          selectorType: PhoneInputSelectorType.DIALOG,
          showFlags: true,
          useEmoji: true,
          trailingSpace: false,
        ),
      ),
    );
  }
}

/// ─────────────────────────────────────────────
/// 6. Italic underline toggle link (e.g. "or login with phone")
/// ─────────────────────────────────────────────
class AuthToggleLink extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const AuthToggleLink({super.key, required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        text,
        style: TextStyle(
          color: MyTheme.accent_color,
          fontStyle: FontStyle.italic,
          fontSize: 11.sp,
          decoration: TextDecoration.underline,
          decorationColor: MyTheme.accent_color,
        ),
      ),
    );
  }
}

/// ─────────────────────────────────────────────
/// 7. Primary action button (Log in / Sign up)
/// ─────────────────────────────────────────────
class AuthPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 40.h,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: MyTheme.accent_color,
          disabledBackgroundColor: MyTheme.accent_color.withOpacity(0.5),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
        ),
        onPressed: onPressed,
        child: Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// ─────────────────────────────────────────────
/// 8. Bottom row: "Already have account? Log in"
/// ─────────────────────────────────────────────
class AuthBottomRow extends StatelessWidget {
  final String questionText;
  final String actionText;
  final VoidCallback onTap;

  const AuthBottomRow({
    super.key,
    required this.questionText,
    required this.actionText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          questionText,
          style: TextStyle(color: MyTheme.font_grey, fontSize: 12.sp),
        ),
        SizedBox(width: 8.w),
        GestureDetector(
          onTap: onTap,
          child: Text(
            actionText,
            style: TextStyle(
              color: MyTheme.accent_color,
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}