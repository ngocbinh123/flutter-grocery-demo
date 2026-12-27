import 'package:flutter_web_plugins/url_strategy.dart';

/// The app has no deep links, so it leaves the address of the page alone.
void configureUrls() => setUrlStrategy(null);
