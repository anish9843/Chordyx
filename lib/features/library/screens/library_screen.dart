import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/models/chord.dart';
import '../../../shared/widgets/fretboard_widget.dart';
import '../providers/chord_library_provider.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.pop()),
        title: const Text('Chord Library'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: _SearchBar(),
        ),
      ),
      body: Column(
        children: [
          _DifficultyFilter(),
          Expanded(child: _ChordGrid()),
        ],
      ),
    );
  }
}

class _SearchBar extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: TextField(
        onChanged: (v) => ref.read(searchQueryProvider.notifier).state = v,
        decoration: InputDecoration(
          hintText: 'Search — try "Am" or "major"',
          hintStyle: TextStyle(color: cs.onSurfaceVariant, fontSize: 13),
          prefixIcon: Icon(Icons.search, color: cs.onSurfaceVariant, size: 20),
          filled: true,
          fillColor: cs.surfaceContainerLow,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
          isDense: true,
        ),
      ),
    );
  }
}

class _DifficultyFilter extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(difficultyFilterProvider);
    const options = [
      (label: 'All', value: null as String?),
      (label: 'Beginner', value: 'beginner'),
      (label: 'Intermediate', value: 'intermediate'),
      (label: 'Advanced', value: 'advanced'),
    ];
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: options
            .map(
              (opt) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(opt.label),
                  selected: selected == opt.value,
                  onSelected: (_) => ref
                      .read(difficultyFilterProvider.notifier)
                      .state = opt.value,
                  showCheckmark: false,
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _ChordGrid extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chordsAsync = ref.watch(filteredChordsProvider);
    return chordsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (chords) {
        if (chords.isEmpty) {
          return Center(
            child: Text(
              'No chords found',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          );
        }
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.75,
          ),
          itemCount: chords.length,
          itemBuilder: (context, i) => _ChordCard(chord: chords[i]),
        );
      },
    );
  }
}

class _ChordCard extends StatelessWidget {
  final Chord chord;
  const _ChordCard({required this.chord});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surfaceContainerLow,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => _ChordDetailSheet(chord: chord),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    chord.symbol,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                          color: cs.primary,
                        ),
                  ),
                  _DifficultyDot(chord.difficulty),
                ],
              ),
              Text(
                chord.name,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Center(
                  child: FretboardWidget(chord: chord, width: 130, height: 160),
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 4,
                children: chord.notes
                    .map(
                      (n) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: cs.primaryContainer.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          n.displayName,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: cs.onPrimaryContainer,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DifficultyDot extends StatelessWidget {
  final String difficulty;
  const _DifficultyDot(this.difficulty);

  @override
  Widget build(BuildContext context) {
    final color = difficulty == 'beginner'
        ? const Color(0xFF34C759)
        : difficulty == 'intermediate'
            ? const Color(0xFFFF9500)
            : const Color(0xFFFF3B30);
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _ChordDetailSheet extends StatelessWidget {
  final Chord chord;
  const _ChordDetailSheet({required this.chord});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return DraggableScrollableSheet(
      initialChildSize: 0.65,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      builder: (_, controller) => Container(
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: ListView(
          controller: controller,
          padding: const EdgeInsets.all(24),
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: cs.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              chord.name,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              '${chord.instrument.displayName} · ${chord.difficulty}',
              style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13),
            ),
            const SizedBox(height: 24),
            Center(
              child: FretboardWidget(chord: chord, width: 220, height: 270),
            ),
            const SizedBox(height: 24),
            Text(
              'Notes',
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: chord.notes
                  .map(
                    (n) => Chip(
                      label: Text(
                        n.displayName,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      backgroundColor: cs.primaryContainer,
                      side: BorderSide.none,
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 20),
            Text(
              'String guide',
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            _StringGuide(chord: chord),
          ],
        ),
      ),
    );
  }
}

class _StringGuide extends StatelessWidget {
  final Chord chord;
  const _StringGuide({required this.chord});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final voicing = chord.primaryVoicing;
    final strings = chord.instrument.openStringNames;
    return Column(
      children: List.generate(voicing.frets.length, (i) {
        final fret = voicing.frets[i];
        final finger = voicing.fingers[i];
        final label = fret == -1
            ? 'Muted'
            : fret == 0
                ? 'Open string'
                : 'Fret $fret — Finger $finger';
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Text(
                  strings[i],
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: cs.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(label, style: TextStyle(color: cs.onSurface, fontSize: 13)),
            ],
          ),
        );
      }),
    );
  }
}
