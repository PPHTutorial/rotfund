import 'package:logger/logger.dart';

/// Global logger instance
final appLogger = Logger(
  printer: PrettyPrinter(
    methodCount: 2,
    errorMethodCount: 8,
    lineLength: 120,
    colors: true,
    printEmojis: true,
    printTime: true,
  ),
);

/// Production logger (minimal output)
final productionLogger = Logger(
  printer: SimplePrinter(colors: false, printTime: false),
  level: Level.warning,
);
