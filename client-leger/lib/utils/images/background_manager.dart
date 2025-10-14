import 'package:client_leger/utils/constants/assets/background-images.dart';
import 'package:flutter/material.dart';

class AppBackground {
  static ImageProvider? _provider;
  static int? _cacheWidth;

  static ImageProvider getOrCreate(BuildContext context) {
    final media = MediaQuery.of(context);
    final pxWidth = (media.size.width * media.devicePixelRatio).round();

    if (_provider == null || _cacheWidth != pxWidth) {
      _cacheWidth = pxWidth;
      _provider = ResizeImage(BackgroundImages.background, width: pxWidth);
    }
    return _provider!;
  }

  static Future<void> precache(BuildContext context) async {
    final img = getOrCreate(context);
    await precacheImage(img, context);
  }
}

class AppMenuBackground {
  static const AssetImage _asset = AssetImage(
    'assets/images/backgrounds/title_page_bgd17.jpg',
  );
  static ImageProvider? _provider;
  static int? _cacheWidth;

  static ImageProvider getOrCreate(BuildContext context) {
    final media = MediaQuery.of(context);
    final pxWidth = (media.size.width * media.devicePixelRatio).round();
    if (_provider == null || _cacheWidth != pxWidth) {
      _cacheWidth = pxWidth;
      _provider = ResizeImage(_asset, width: pxWidth);
    }
    return _provider!;
  }

  static Future<void> precache(BuildContext context) async {
    final img = getOrCreate(context);
    await precacheImage(img, context);
  }
}
