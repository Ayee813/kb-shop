import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

class MaterailOrderPage extends StatelessWidget {
  const MaterailOrderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return FScaffold(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(FIcons.layers, size: 60),
            SizedBox(height: 16),
            Text(
              "Material Order Page",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
