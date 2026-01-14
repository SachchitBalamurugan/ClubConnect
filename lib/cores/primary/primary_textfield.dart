import 'package:bpa_2026_event_app/cores/consts/consts.dart';

class PrimaryTextfield extends StatelessWidget {
  final String? labelText;
  final String? hintText;
  final TextInputType textInputType;
  final TextInputAction? textInputAction;
  final TextEditingController controller;
  final Icon? icon;
  final String? defaultValue;
  final bool enabled;
  final bool? readOnly;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final String? Function(String?)? validator;

  PrimaryTextfield({
    super.key,
    this.labelText,
    this.hintText,
    required this.textInputType,
    required this.controller,
    this.icon,
    this.textInputAction = TextInputAction.next,
    this.defaultValue,
    this.enabled = true,
    this.readOnly,
    this.onTap,
    this.onChanged,
    this.validator,
  }) {
    if (defaultValue != null && controller.text.isEmpty) {
      controller.text = defaultValue!;
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: textInputType,
      textInputAction: textInputAction,
      readOnly: readOnly ?? false,
      onChanged: onChanged,
      onTap: onTap,
      enabled: enabled,
      validator: validator,
      style: Theme.of(context).textTheme.bodySmall,
      
      decoration: InputDecoration(
        hintText: hintText,
        labelText: labelText,
        prefixIcon: icon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Colors.black,
          ),
        ),
      ),
    );
  }
}
