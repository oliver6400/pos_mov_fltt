import 'dart:html' as html;

void logInfo(String msg) {
  try {
    html.window.console.log(msg);
  } catch (_) {
    // ignore
  }
}

void logError(String msg) {
  try {
    html.window.console.error(msg);
  } catch (_) {
    // ignore
  }
}
