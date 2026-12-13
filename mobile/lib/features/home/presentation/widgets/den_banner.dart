import 'package:material_ui/material_ui.dart';

class DenBanner extends StatelessWidget {
  const DenBanner({super.key, this.height = 272});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Image.asset(
        'assets/images/den_main.png',
        height: height,
        fit: BoxFit.contain,
      ),
    );
  }
}
