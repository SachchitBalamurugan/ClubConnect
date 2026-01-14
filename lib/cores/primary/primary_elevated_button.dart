import 'package:bpa_2026_event_app/cores/consts/consts.dart';

class PrimaryElevatedButton extends StatelessWidget {
  final String buttonName;
  final VoidCallback onPressed;
  final Size? size;

  const PrimaryElevatedButton({
    super.key,
    required this.buttonName,
    required this.onPressed,
    this.size,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = getScreenSize(context).width;
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.orangeAccent,
        fixedSize: size ?? Size(screenWidth * 0.95, 50),
      ),
      child: buildText(
        context,
        text: buttonName,
        themeSelect: (t) => t.bodySmall!.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
      ),
    );
  }
}
