import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
// Conditional imports for web platform
import 'web_safe_image_stub.dart'
    if (dart.library.html) 'web_safe_image_web.dart'
    as web_helper;

/// A widget that displays network images safely on web platform.
/// On web, it renders actual HTML <img> tags to avoid CORS canvas issues.
/// On mobile platforms, it uses the standard Image.network widget.
class WebSafeImage extends StatefulWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final Widget Function(BuildContext, Object, StackTrace?)? errorBuilder;
  final Widget Function(BuildContext, Widget, ImageChunkEvent?)? loadingBuilder;
  final BorderRadius? borderRadius;

  const WebSafeImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit,
    this.errorBuilder,
    this.loadingBuilder,
    this.borderRadius,
  });

  @override
  State<WebSafeImage> createState() => _WebSafeImageState();
}

class _WebSafeImageState extends State<WebSafeImage> {
  bool _imageError = false;
  String? _viewType;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      _registerWebImage();
    }
  }

  void _registerWebImage() {
    _viewType =
        'web-image-${widget.imageUrl.hashCode}-${DateTime.now().millisecondsSinceEpoch}';

    web_helper.registerWebViewFactory(_viewType!, (int viewId) {
      final imgElement = web_helper.createImageElement()
        ..src = widget.imageUrl
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.objectFit = _getObjectFit()
        ..style.display = 'block';

      if (widget.borderRadius != null) {
        final radius = widget.borderRadius!.topLeft.x;
        imgElement.style.borderRadius = '${radius}px';
      }

      imgElement.onError.listen((_) {
        if (mounted) {
          setState(() {
            _imageError = true;
          });
        }
      });

      return imgElement;
    });
  }

  String _getObjectFit() {
    switch (widget.fit) {
      case BoxFit.contain:
        return 'contain';
      case BoxFit.fill:
        return 'fill';
      case BoxFit.cover:
        return 'cover';
      case BoxFit.fitWidth:
        return 'scale-down';
      case BoxFit.fitHeight:
        return 'scale-down';
      case BoxFit.none:
        return 'none';
      case BoxFit.scaleDown:
        return 'scale-down';
      default:
        return 'cover';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) {
      // Mobile platform - use standard Image.network
      final imageWidget = Image.network(
        widget.imageUrl,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        errorBuilder: widget.errorBuilder,
        loadingBuilder: widget.loadingBuilder,
      );

      if (widget.borderRadius != null) {
        return ClipRRect(
          borderRadius: widget.borderRadius!,
          child: imageWidget,
        );
      }

      return imageWidget;
    }

    // Web platform - use HTML img element
    if (_imageError && widget.errorBuilder != null) {
      return SizedBox(
        width: widget.width,
        height: widget.height,
        child: widget.errorBuilder!.call(
          context,
          Exception('Failed to load image'),
          null,
        ),
      );
    }

    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: _viewType == null
          ? const SizedBox.shrink()
          : HtmlElementView(viewType: _viewType!),
    );
  }
}
