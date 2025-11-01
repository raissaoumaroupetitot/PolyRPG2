import 'package:flutter/material.dart';
import 'package:client_leger/utils/theme/theme_config.dart';

class ThemedBackground extends StatelessWidget {
  final Widget child;

  const ThemedBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Color>(
      valueListenable: ThemeConfig.backgroundBaseColor,
      builder: (context, base, _) {
        return ValueListenableBuilder<double>(
          valueListenable: ThemeConfig.backgroundFadeStrength,
          builder: (context, fade, __) {
            final f = fade.clamp(0.0, 0.3);
            final top = base.withValues(alpha: (1.0 - f).clamp(0.85, 1.0));
            final bottom = base;

            return Stack(
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [top, bottom],
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: const Alignment(0, -0.3),
                          radius: 1.2,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.03),
                          ],
                          stops: const [0.6, 1.0],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned.fill(child: child),
              ],
            );
          },
        );
      },
    );
  }
}
