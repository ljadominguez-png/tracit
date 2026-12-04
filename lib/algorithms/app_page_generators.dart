import 'dart:math';

class AppPagePreset {
  const AppPagePreset({
    required this.id,
    required this.name,
    required this.description,
    required this.recommendedFrames,
    required this.sequence,
  });

  final String id;
  final String name;
  final String description;
  final int recommendedFrames;
  final List<String> sequence;
}

class AppPageGenerator {
  static const List<String> processCatalog = [
    'BrowserTab.exe',
    'CodeEditor.app',
    'MusicPlayer.svc',
    'Terminal.sh',
    'PhotoVault.bin',
    'ChatClient.pkg',
    'DockerDaemon.sys',
    'NoteSync.d',
    'ShaderCache.vk',
    'AudioMixer.pcm',
    'CloudDrive.mnt',
    'CompilerJob.elf',
  ];

  static const List<AppPagePreset> presets = [
    AppPagePreset(
      id: 'tie_break_lab',
      name: 'Tie-Breaker Lab',
      description: 'Forces equal frequency counts to contrast FIFO vs LRU tie resolution.',
      recommendedFrames: 3,
      sequence: [
        'BrowserTab.exe',
        'CodeEditor.app',
        'MusicPlayer.svc',
        'BrowserTab.exe',
        'CodeEditor.app',
        'Terminal.sh',
        'PhotoVault.bin',
        'MusicPlayer.svc',
        'ChatClient.pkg',
        'BrowserTab.exe',
        'Terminal.sh',
        'DockerDaemon.sys',
      ],
    ),
    AppPagePreset(
      id: 'aging_showcase',
      name: 'Cache Pollution & Aging',
      description: 'Early burst inflates BrowserTab.exe frequency before workload shifts.',
      recommendedFrames: 3,
      sequence: [
        'BrowserTab.exe',
        'BrowserTab.exe',
        'BrowserTab.exe',
        'BrowserTab.exe',
        'CodeEditor.app',
        'Terminal.sh',
        'CompilerJob.elf',
        'ShaderCache.vk',
        'DockerDaemon.sys',
        'CodeEditor.app',
        'Terminal.sh',
        'CompilerJob.elf',
        'ShaderCache.vk',
        'DockerDaemon.sys',
      ],
    ),
    AppPagePreset(
      id: 'dev_workstation',
      name: 'Fedora Dev Session',
      description: 'Realistic multi-process desktop working set with periodic background sync.',
      recommendedFrames: 4,
      sequence: [
        'Terminal.sh',
        'CodeEditor.app',
        'DockerDaemon.sys',
        'BrowserTab.exe',
        'CodeEditor.app',
        'Terminal.sh',
        'CompilerJob.elf',
        'CodeEditor.app',
        'ChatClient.pkg',
        'Terminal.sh',
        'CloudDrive.mnt',
        'DockerDaemon.sys',
        'BrowserTab.exe',
        'AudioMixer.pcm',
      ],
    ),
  ];

  static List<String> generateRandomSequence({
    int length = 14,
    int distinctPoolSize = 6,
    int? seed,
  }) {
    final rng = Random(seed);
    final pool = List<String>.from(processCatalog)..shuffle(rng);
    final activePool = pool.take(distinctPoolSize.clamp(3, processCatalog.length)).toList();

    final result = <String>[];
    String? lastPicked;
    for (var i = 0; i < length; i++) {
      // Weighted locality: 45% chance to reuse one of the first 3 "hot" apps
      final pickHot = rng.nextDouble() < 0.45;
      final candidatePool = pickHot ? activePool.take(3).toList() : activePool;
      var chosen = candidatePool[rng.nextInt(candidatePool.length)];
      if (chosen == lastPicked && candidatePool.length > 1) {
        chosen = candidatePool[(candidatePool.indexOf(chosen) + 1) % candidatePool.length];
      }
      result.add(chosen);
      lastPicked = chosen;
    }
    return result;
  }
}