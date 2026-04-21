import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/models/instrument.dart';
import '../../../shared/providers/instrument_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final instrument = ref.watch(selectedInstrumentProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Header(),
              const SizedBox(height: 32),
              _InstrumentSelector(selected: instrument, ref: ref),
              const SizedBox(height: 32),
              Text(
                'What do you want to do?',
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: 14),
              const _FeatureCard(
                icon: Icons.mic_rounded,
                title: 'Chord Detector',
                description: 'Play something — find out what chord it is',
                accentColor: Color(0xFFE08C1A),
                route: '/detector',
              ),
              const SizedBox(height: 12),
              const _FeatureCard(
                icon: Icons.library_music_rounded,
                title: 'Chord Library',
                description: 'Browse all chords with fingering diagrams',
                accentColor: Color(0xFF1A9E7E),
                route: '/library',
              ),
              const SizedBox(height: 12),
              const _FeatureCard(
                icon: Icons.track_changes_rounded,
                title: 'Practice Mode',
                description: 'Play target chords and get accuracy scored',
                accentColor: Color(0xFF7A5CE8),
                route: '/practice',
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: cs.primaryContainer,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            Icons.music_note_rounded,
            color: cs.onPrimaryContainer,
            size: 22,
          ),
        ),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Chordyx',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
            ),
            Text(
              'Your chord companion',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ],
    );
  }
}

class _InstrumentSelector extends StatelessWidget {
  final Instrument selected;
  final WidgetRef ref;
  const _InstrumentSelector({required this.selected, required this.ref});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'INSTRUMENT',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: cs.onSurfaceVariant,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 10),
        SegmentedButton<Instrument>(
          showSelectedIcon: false,
          segments: Instrument.values
              .map(
                (i) => ButtonSegment<Instrument>(
                  value: i,
                  label: Text(i.displayName),
                ),
              )
              .toList(),
          selected: {selected},
          onSelectionChanged: (s) =>
              ref.read(selectedInstrumentProvider.notifier).state = s.first,
          expandedInsets: EdgeInsets.zero,
        ),
      ],
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title, description, route;
  final Color accentColor;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.accentColor,
    required this.route,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: cs.surfaceContainerLow,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(route),
        splashColor: accentColor.withOpacity(0.08),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(isDark ? 0.18 : 0.10),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: accentColor, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 13,
                color: cs.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
