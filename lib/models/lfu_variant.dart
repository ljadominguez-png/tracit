enum LfuVariant {
  standardFifo(
    id: 'standard_fifo',
    shortLabel: 'LFU + FIFO',
    title: 'Standard LFU (FIFO Tie-Breaker)',
    summary:
        'Evicts the page with the lowest access frequency. Ties are broken by earliest arrival time (First-In, First-Out).',
    technicalRule:
        'argmin_f (freq(f), loadedAtStep(f)) — static arrival order breaks ties deterministically.',
  ),
  lfuLru(
    id: 'lfu_lru',
    shortLabel: 'LFU + LRU',
    title: 'LFU + LRU Tie-Breaker',
    summary:
        'Evicts the page with the lowest access frequency. Ties are broken by oldest last-used timestamp (Least Recently Used).',
    technicalRule:
        'argmin_f (freq(f), lastUsedStep(f)) — recency breaks frequency ties to protect recently active processes.',
  ),
  lfuAging(
    id: 'lfu_aging',
    shortLabel: 'LFU + AGING',
    title: 'LFU with Periodic Aging Decay',
    summary:
        'Periodically halves all frame frequencies every N steps (shift right by 1) so historically heavy pages decay and can be evicted.',
    technicalRule:
        'Every K steps: freq(f) = max(1, freq(f) >> 1) before evaluation; evicts argmin_f (freq(f), loadedAtStep(f)).',
  );

  const LfuVariant({
    required this.id,
    required this.shortLabel,
    required this.title,
    required this.summary,
    required this.technicalRule,
  });

  final String id;
  final String shortLabel;
  final String title;
  final String summary;
  final String technicalRule;
}