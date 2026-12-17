/// Picks the SQLite backend for the platform. Call once before any database use.
library;

export 'database_factory_io.dart'
    if (dart.library.js_interop) 'database_factory_web.dart';
