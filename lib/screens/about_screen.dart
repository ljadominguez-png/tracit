import 'package:flutter/material.dart';
import '../theme/neo_brutalist_theme.dart';
import '../widgets/neo_brutalist_container.dart';

class _GlossaryTerm {
  const _GlossaryTerm({required this.term, required this.definition});

  final String term;
  final String definition;
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const List<String> _authors = [
    'Bargado, Jhadieja D.',
    'Dominguez, Laurence Jhon A.',
    'Fuerte, Marvin',
    'Pere, Joshua Michael',
  ];

  static const List<_GlossaryTerm> _glossaryTerms = [
    _GlossaryTerm(
      term: 'Page Fault',
      definition:
          'Occurs when a running process accesses a virtual memory page that is not currently resident in any physical RAM frame, requiring the OS to load it from secondary storage.',
    ),
    _GlossaryTerm(
      term: 'Hit Ratio',
      definition:
          'The percentage of total memory references resolved directly from physical RAM frames without triggering a page fault (Hits divided by Total References times 100%).',
    ),
    _GlossaryTerm(
      term: 'Frequency Count',
      definition:
          'A per-frame counter tracking how many times the resident page has been referenced since being loaded into physical memory.',
    ),
    _GlossaryTerm(
      term: 'Victim Frame',
      definition:
          'The physical frame selected for eviction when all frames are occupied during a page fault—specifically the frame holding the lowest frequency count.',
    ),
    _GlossaryTerm(
      term: 'Tie-Breaker (FIFO / LRU)',
      definition:
          'Deterministic rule invoked when two or more frames share the identical lowest frequency count: FIFO evicts the earliest loaded page, while LRU evicts the least recently accessed page.',
    ),
    _GlossaryTerm(
      term: 'Aging / Frequency Decay',
      definition:
          'Periodic right-shift (halving) of frequency counters every K references so pages with heavy early bursts gradually decay and do not permanently pollute the cache.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final accentColor = Theme.of(context).colorScheme.primary;
    final accentSoftColor = Theme.of(context).colorScheme.primaryContainer;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NeoCard(
            color: accentSoftColor,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: accentColor,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: NeoColors.inkBlack, width: 2.5),
                  ),
                  child: const Icon(
                    Icons.code_rounded,
                    size: 26,
                    color: NeoColors.inkBlack,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DEVELOPERS & AUTHORS',
                        style: monoStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w900,
                          color: NeoColors.inkBlack,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: _authors.map((author) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: NeoColors.cardSurface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: NeoColors.inkBlack,
                                width: 1.8,
                              ),
                            ),
                            child: Text(
                              author,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: NeoColors.inkBlack,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Built with Flutter Web, BLoC Pattern, and Neo-Brutalist Desktop UI for Operating Systems Page Replacement Simulation.',
                        style: monoStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: NeoColors.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          NeoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'KEY OPERATING SYSTEMS TERMS',
                  style: monoStyle(fontSize: 13, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 12),
                ..._glossaryTerms.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: NeoColors.cardWell,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: NeoColors.inkBlack, width: 2),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.term,
                            style: monoStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: NeoColors.inkBlack,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.definition,
                            style: const TextStyle(
                              fontSize: 12.5,
                              height: 1.4,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 16),
          NeoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: 8,
                  spacing: 10,
                  children: [
                    Text(
                      'LICENSES & OPEN-SOURCE ATTRIBUTIONS',
                      style: monoStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    NeoPillButton(
                      label: 'VIEW FLUTTER LICENSES',
                      icon: Icons.gavel_rounded,
                      compact: true,
                      onPressed: () => showLicensePage(
                        context: context,
                        applicationName: 'LFU Page Studio',
                        applicationVersion: '1.0.0',
                        applicationLegalese:
                            'MIT License © 2026 Bargado, Jhadieja D.; Dominguez, Laurence Jhon A.; Fuerte, Marvin; Pere, Joshua Michael',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: NeoColors.cardWell,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: NeoColors.inkBlack, width: 2),
                  ),
                  child: Text(
                    'Application License: MIT License — Copyright (c) 2026\n'
                    'Authors: Bargado, Jhadieja D. • Dominguez, Laurence Jhon A. • Fuerte, Marvin • Pere, Joshua Michael\n'
                    '• Flutter SDK (BSD-3-Clause License)\n'
                    '• flutter_bloc & equatable (MIT License)\n'
                    '• google_fonts — Space Grotesk & JetBrains Mono (SIL Open Font License 1.1)',
                    style: monoStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: NeoColors.inkBlack,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}