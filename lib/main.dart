import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'services/quake_feed.dart';
import 'view_models/quake_view_model.dart';
import 'views/feed_page.dart';

void main() {
  const demo = bool.fromEnvironment('DEMO');
  const scenario = String.fromEnvironment('SCENARIO', defaultValue: 'sample');
  runApp(
    QuakeLog(feed: demo ? DemoFeed(scenario) : const UsgsFeed(), demo: demo),
  );
}

class QuakeLog extends StatelessWidget {
  const QuakeLog({super.key, required this.feed, this.demo = false});

  final QuakeFeed feed;
  final bool demo;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => QuakeViewModel(feed)..load(),
      child: MaterialApp(
        title: 'Quake Log',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme:
              ColorScheme.fromSeed(
                seedColor: const Color(0xff71dfb5),
                brightness: Brightness.dark,
              ).copyWith(
                primary: const Color(0xff89e2bc),
                surface: const Color(0xff111c1d),
                onSurface: const Color(0xffecf6f2),
                onSurfaceVariant: const Color(0xffb8ccc5),
              ),
          scaffoldBackgroundColor: const Color(0xff111c1d),
          useMaterial3: true,
        ),
        home: FeedPage(demo: demo),
      ),
    );
  }
}
