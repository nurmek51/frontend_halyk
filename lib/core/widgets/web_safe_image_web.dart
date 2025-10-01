// Web implementation using dart:html and dart:ui_web
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
// ignore: avoid_web_libraries_in_flutter
import 'dart:ui_web' as ui_web;

void registerWebViewFactory(
  String viewType,
  html.Element Function(int) factory,
) {
  ui_web.platformViewRegistry.registerViewFactory(viewType, factory);
}

html.ImageElement createImageElement() {
  return html.ImageElement();
}
