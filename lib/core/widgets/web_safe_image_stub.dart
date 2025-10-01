// Stub implementation for non-web platforms
// This file is used when the app is not running on web

void registerWebViewFactory(String viewType, Function factory) {
  throw UnsupportedError('Platform views are only supported on web');
}

dynamic createImageElement() {
  throw UnsupportedError('Image element is only supported on web');
}
