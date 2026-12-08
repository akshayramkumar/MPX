import 'package:material_ui/material_ui.dart';

import '../models/quake.dart';

String formatQuakeTime(BuildContext context, DateTime time) {
  final local = time.toLocal();
  final formats = MaterialLocalizations.of(context);
  return '${formats.formatShortDate(local)} · '
      '${formats.formatTimeOfDay(TimeOfDay.fromDateTime(local))} local';
}

class QuakeDetail extends StatefulWidget {
  const QuakeDetail({
    super.key,
    required this.quakes,
    required this.initialIndex,
  });

  final List<Quake> quakes;
  final int initialIndex;

  @override
  State<QuakeDetail> createState() => _QuakeDetailState();
}

class _QuakeDetailState extends State<QuakeDetail> {
  late int _index = widget.initialIndex;
  late final _controller = PageController(initialPage: _index);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpToPage(index);
      return;
    }
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Earthquake details')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              children: [
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    onPageChanged: (index) => setState(() => _index = index),
                    itemCount: widget.quakes.length,
                    itemBuilder: (_, index) => _Event(
                      quake: widget.quakes[index],
                      active: index == _index,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'Previous earthquake',
                        onPressed: _index > 0 ? () => _goTo(_index - 1) : null,
                        icon: const Icon(Icons.chevron_left),
                      ),
                      Expanded(
                        child: Text(
                          'Event ${_index + 1} of ${widget.quakes.length}',
                          textAlign: TextAlign.center,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Next earthquake',
                        onPressed: _index < widget.quakes.length - 1
                            ? () => _goTo(_index + 1)
                            : null,
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Event extends StatelessWidget {
  const _Event({required this.quake, required this.active});

  final Quake quake;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final magnitude = quake.magnitude.toStringAsFixed(1);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      children: [
        Text(quake.place, style: text.headlineMedium),
        const SizedBox(height: 8),
        Text(formatQuakeTime(context, quake.time)),
        const SizedBox(height: 24),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Magnitude', style: text.titleMedium),
                Text(
                  magnitude,
                  style: text.displayMedium?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                // the bar fills when this event becomes the active page
                TweenAnimationBuilder<double>(
                  duration: reducedMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 750),
                  curve: Curves.easeOutCubic,
                  tween: Tween(
                    begin: 0,
                    end: active ? (quake.magnitude / 10).clamp(0.0, 1.0) : 0,
                  ),
                  builder: (context, value, _) => ExcludeSemantics(
                    child: LinearProgressIndicator(
                      value: value,
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text('Depth', style: text.titleMedium),
        Text('${quake.depth.toStringAsFixed(1)} km'),
        const SizedBox(height: 16),
        Text('Coordinates', style: text.titleMedium),
        Text(
          'Lat ${quake.latitude.toStringAsFixed(2)}° · '
          'Lon ${quake.longitude.toStringAsFixed(2)}°',
        ),
        const SizedBox(height: 16),
        if (active) const Text('Swipe or use the arrows to compare events.'),
      ],
    );
  }
}
