import 'dart:developer' as developer;

void logInfo(String msg) {
  developer.log(msg, name: 'TIENDAAPP', level: 0);
}

void logError(String msg) {
  developer.log(msg, name: 'TIENDAAPP', level: 1000);
}
