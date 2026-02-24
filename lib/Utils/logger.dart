// Conditional import: use web console on web, developer log on other platforms
import 'logger_io.dart' if (dart.library.html) 'logger_web.dart';
