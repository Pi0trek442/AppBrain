import 'package:flutter/material.dart';

/// Centre son contenu et permet de le faire défiler s'il dépasse l'écran
/// (petit téléphone, clavier ouvert, mode paysage).
class ScrollableCenter extends StatelessWidget {
  final Widget child;
  const ScrollableCenter({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: constraints.maxWidth,
            minHeight: constraints.maxHeight,
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}
