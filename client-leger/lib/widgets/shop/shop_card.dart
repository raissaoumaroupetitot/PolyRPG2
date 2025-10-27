import 'package:flutter/material.dart';

class ShopCard extends StatelessWidget {
  final String imageUrl;
  final String title;
  final String subtitle; // e.g., price text
  final bool useAsset;
  final BoxFit imageFit;
  final double cornerRadius;
  final double? imageAspectRatio; // width / height for image area when provided
  final double imageScale; // visual zoom (1.0 = no zoom)
  final int imageFlex; // relative height of image area in the card column
  final int detailsFlex; // relative height of text area in the card column
  final Widget?
  action; // optional action widget shown inside the card (e.g., buy button)

  const ShopCard({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.subtitle,
    this.useAsset = false,
    this.imageFit = BoxFit.contain,
    this.cornerRadius = 48,
    this.imageAspectRatio,
    this.imageScale = 1.0,
    this.imageFlex = 3,
    this.detailsFlex = 2,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.6),
        borderRadius: BorderRadius.circular(cornerRadius),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Make image area smaller and avoid cropping
          Flexible(
            flex: imageFlex,
            child: ClipRRect(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(cornerRadius),
                topRight: Radius.circular(cornerRadius),
              ),
              child: Container(
                color: Colors.black45,
                alignment: Alignment.center,
                child: imageAspectRatio != null
                    ? AspectRatio(
                        aspectRatio: imageAspectRatio!,
                        child: Transform.scale(
                          scale: imageScale,
                          alignment: Alignment.center,
                          child: useAsset
                              ? Image.asset(
                                  imageUrl,
                                  fit: imageFit,
                                  errorBuilder: (context, error, stack) =>
                                      const Icon(
                                        Icons.image_not_supported,
                                        color: Colors.white54,
                                      ),
                                )
                              : Image.network(
                                  imageUrl,
                                  fit: imageFit,
                                  errorBuilder: (context, error, stack) =>
                                      const Icon(
                                        Icons.image_not_supported,
                                        color: Colors.white54,
                                      ),
                                ),
                        ),
                      )
                    : Transform.scale(
                        scale: imageScale,
                        alignment: Alignment.center,
                        child: useAsset
                            ? Image.asset(
                                imageUrl,
                                fit: imageFit,
                                errorBuilder: (context, error, stack) =>
                                    const Icon(
                                      Icons.image_not_supported,
                                      color: Colors.white54,
                                    ),
                              )
                            : Image.network(
                                imageUrl,
                                fit: imageFit,
                                errorBuilder: (context, error, stack) =>
                                    const Icon(
                                      Icons.image_not_supported,
                                      color: Colors.white54,
                                    ),
                              ),
                      ),
              ),
            ),
          ),
          Flexible(
            flex: detailsFlex,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 24,
                      fontFamily: 'Papyrus',
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Papyrus',
                    ),
                  ),
                  if (action != null) ...[
                    const SizedBox(height: 8),
                    Align(alignment: Alignment.centerRight, child: action!),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
