import 'package:bpa_2026_event_app/cores/consts/consts.dart';


class PrimaryCommonButton extends StatelessWidget {
  final VoidCallback onTap;
  final String text;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final Color? backgroundColor;
  final Color? textColor;
  final TextStyle? textStyle;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final double elevation;

  const PrimaryCommonButton({
    super.key,
    required this.onTap,
    required this.text,
    this.leadingIcon,
    this.trailingIcon,
    this.backgroundColor,
    this.textColor,
    this.textStyle,
    this.padding,
    this.borderRadius = 10.0,
    this.elevation = 2.5,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final buttonColor = backgroundColor ?? CommonColor.cFabColor;

    return Material(
      color: Colors.transparent,
      elevation: elevation,
      borderRadius: BorderRadius.circular(borderRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        splashColor: Colors.white24,
        child: Ink(
          decoration: BoxDecoration(
            color: buttonColor,
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          padding:
              padding ??
              const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (leadingIcon != null) ...[
                Icon(leadingIcon, color: textColor ?? Colors.white, size: 20),
                const SizedBox(width: 8),
              ],

              buildText(
                context,
                text: text,
                themeSelect: (t) => t.bodySmall!.copyWith(
                  color: textColor ?? Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),

              if (trailingIcon != null) ...[
                const SizedBox(width: 8),
                Icon(trailingIcon, color: textColor ?? Colors.white, size: 22),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
