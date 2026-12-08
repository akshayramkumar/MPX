import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../view_models/quake_view_model.dart';
import 'quake_detail.dart';

class FeedPage extends StatelessWidget {
  const FeedPage({super.key, required this.demo});

  final bool demo;

  @override
  Widget build(BuildContext context) {
    final model = context.watch<QuakeViewModel>();
    final state = model.state;
    final quakes = state.visibleQuakes;
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quake Log'),
        leading: Icon(Icons.multiline_chart, color: colors.primary),
        actions: [
          IconButton(
            tooltip: 'Refresh feed',
            onPressed: state.status == FeedStatus.loading ? null : model.load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: RefreshIndicator(
              onRefresh: model.load,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            demo ? 'DEMO DATA' : 'USGS EARTHQUAKE FEED',
                            style: TextStyle(
                              color: colors.primary,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.8,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Earthquakes this week',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 4),
                          const Text('Magnitude 2.5 and up · Past 7 days'),
                          const SizedBox(height: 18),
                          if (state.status == FeedStatus.ready)
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final minimum in [2.5, 4.0, 5.0, 6.0])
                                  ChoiceChip(
                                    label: Text(
                                      'M ${minimum.toStringAsFixed(1)}+',
                                    ),
                                    selected: state.minimumMagnitude == minimum,
                                    onSelected: (_) =>
                                        model.setMinimumMagnitude(minimum),
                                  ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (state.status == FeedStatus.loading)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: _FeedMessage(
                        title: 'Loading earthquakes',
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (state.status == FeedStatus.error)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _FeedMessage(
                        title: 'Couldn’t load earthquakes',
                        message:
                            'Check your connection and try the feed again.',
                        child: FilledButton(
                          onPressed: model.load,
                          child: const Text('Try again'),
                        ),
                      ),
                    )
                  else if (quakes.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _FeedMessage(
                        title: state.quakes.isEmpty
                            ? 'No earthquakes in the feed'
                            : 'No matching earthquakes',
                        message: state.quakes.isEmpty
                            ? 'Pull down to check for new reports.'
                            : 'Try a lower magnitude to see more events.',
                        child: state.quakes.isEmpty
                            ? OutlinedButton(
                                onPressed: model.load,
                                child: const Text('Refresh'),
                              )
                            : OutlinedButton(
                                onPressed: () => model.setMinimumMagnitude(2.5),
                                child: const Text('Reset filter'),
                              ),
                      ),
                    )
                  else ...[
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                      sliver: SliverToBoxAdapter(
                        child: Text(
                          '${quakes.length} ${quakes.length == 1 ? 'event' : 'events'} · Newest first',
                          style: TextStyle(color: colors.onSurfaceVariant),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                      sliver: SliverList.builder(
                        itemCount: quakes.length,
                        itemBuilder: (context, index) {
                          final quake = quakes[index];
                          return Card(
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              title: Text(quake.place),
                              subtitle: Text(
                                'M ${quake.magnitude.toStringAsFixed(1)} · '
                                '${formatQuakeTime(context, quake.time)}',
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => QuakeDetail(
                                    quakes: quakes,
                                    initialIndex: index,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeedMessage extends StatelessWidget {
  const _FeedMessage({required this.title, this.message, required this.child});

  final String title;
  final String? message;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(message!, textAlign: TextAlign.center),
            ],
            const SizedBox(height: 18),
            child,
          ],
        ),
      ),
    );
  }
}
