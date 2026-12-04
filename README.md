# LFU Page Studio

An interactive **OS Virtual Memory & Cache Eviction (LFU) Simulator** built with Flutter and BLoC, styled in a neo-brutalist workspace with multi-theme support, responsive desktop and mobile layouts, animated frame transitions, and step-by-step trace inspection.

* **Live Demo:** https://tracit-294ea.web.app
* **License:** MIT License

---

## Architecture Overview

LFU Page Studio uses a **unidirectional event-driven architecture powered by `flutter_bloc` (`SimulationBloc`)**, separating simulation computation, UI state, and presentation widgets:

* **State & Event Layer (`lib/bloc/`)**
  * Dispatches user and playback intents (`SimulationEvent`) such as stepping forward/backward, toggling play/pause, changing LFU variants or frame counts, applying presets or custom sequences, switching explanation modes, and switching `AppThemeMode`.
  * Computes deterministic simulation steps up front via `LfuEngine` and updates `SimulationState` immutably (`copyWith` + `Equatable`).
* **Domain & Simulation Engine (`lib/algorithms/`, `lib/models/`)**
  * Pure Dart models (`PageFrame`, `SimulationStep`, `HistoryLogEntry`, `LfuVariant`) and simulation/workload generators (`LfuEngine`, `AppPageGenerator`) decoupled from Flutter widgets.
* **Theming & Shell Layer (`lib/theme/`, `lib/widgets/`, `lib/screens/`)**
  * `SimulationState` drives `buildNeoFedoraTheme(state.themeMode)` and `FedoraDesktopShell`, rendering responsive breakpoints (`isCompact` vs. desktop), workspace scaling (`Ctrl + scroll` / `Ctrl + +` / `Ctrl + -` / `Ctrl + 0`), and three top-level views (`Simulate`, `Analysis`, `About`).

---

## Packages Used

* **`flutter` (Flutter SDK):** Cross-platform UI toolkit and Flutter Web renderer (`LayoutBuilder`, `AnimatedSwitcher`, `TweenAnimationBuilder`, `CustomPaint`, `DataTable`, `CallbackShortcuts`).
* **`flutter_bloc`:** Predictable BLoC state management (`BlocProvider`, `BlocBuilder`, `context.read<SimulationBloc>()`) for simulation state, playback timers, history logs, and theme mode.
* **`equatable`:** Value-based equality comparisons for `SimulationEvent` and `SimulationState` to prevent unnecessary rebuilds.
* **`google_fonts`:** Typography pairing expressive display/body text (`Space Grotesk`) with tabular monospace readouts (`JetBrains Mono`).

---

## Visual Legends & Badges

### Frame States & Status Badges (`AnimatedFrameStage`)
* **`HIT +1` (Green highlight / pulse):** The requested page is already resident in physical memory; its frequency counter increments without eviction.
* **`LOAD` (Active theme soft fill + accent badge):** A page fault occurred and the incoming page was placed into an available empty frame.
* **`EVICT` / `OUT: <Process>` (Rose/red highlight + slide-out indicator):** A page fault occurred when all frames were full; the lowest-frequency victim frame (resolved by the active tie-breaker/aging rule) was evicted to make room.
* **`VICTIM?` (Amber highlight):** Highlights the frame currently acting as the next eviction candidate under the active LFU policy.
* **`IDLE` / `EMPTY`:** Frame slot is currently unoccupied or untouched at the selected step.

### Frame Metadata & Trace Matrix Notation
* **`F[k]`:** Physical memory frame index (`0`, `1`, `2`, ...).
* **`F:<n>` (with optional `~`):** Current reference frequency count of the resident page (`~` indicates frequency aging/halving occurred).
* **`I@<step>` / `U@<step>`:** Step number (`1`-based) when the page was **I**nserted (`loadedAtStep + 1`) and last **U**sed (`lastUsedStep + 1`).
* **`IN: <Process>` / `OUT: <Process>`:** Shows the incoming requested page and any evicted victim page for the active step.
* **`HIT` / `FAULT` (`PageReplacementTable`):** Outcome row in the trace matrix indicating whether each reference step hit or faulted.
* **Top-Right Theme Swatches:**
  * **Default (`#D4FF00`):** Acid lime neo-brutalist theme (`Default Theme`).
  * **Blue (`#38BDF8`):** Sky blue neo-brutalist theme (`Blue Theme`).
  * **Pink (`#FF70A6`):** Neo-brutalist pink theme (`Pink Theme`).

---

## Project Structure & Responsibilities

```text
lib/
├── main.dart
├── algorithms/
│   ├── app_page_generators.dart
│   └── lfu_engine.dart
├── bloc/
│   ├── simulation_bloc.dart
│   ├── simulation_event.dart
│   └── simulation_state.dart
├── models/
│   ├── history_log_entry.dart
│   ├── lfu_variant.dart
│   ├── page_frame.dart
│   └── simulation_step.dart
├── screens/
│   ├── about_screen.dart
│   ├── analysis_screen.dart
│   └── simulate_screen.dart
├── theme/
│   └── neo_brutalist_theme.dart
└── widgets/
    ├── animated_frame_stage.dart
    ├── control_setup_pane.dart
    ├── explanation_banner.dart
    ├── fedora_desktop_shell.dart
    ├── floating_playback_bar.dart
    ├── neo_brutalist_container.dart
    └── page_replacement_table.dart
```

## Folder & Class Guide

* **`lib/main.dart`**
  * **`LfuPageStudioApp`**: Root application widget providing `SimulationBloc` and applying `buildNeoFedoraTheme(state.themeMode)` to `MaterialApp`.
  * **`_WorkspaceHost` / `_WorkspaceHostState`**: Handles keyboard shortcuts (`Space`, `Left`/`Right` arrows, `Ctrl + =/- / 0`), `Ctrl + scroll` workspace scaling (`0.7x–1.5x`), `FedoraDesktopShell`, and `IndexedStack` navigation across `SimulateScreen`, `AnalysisScreen`, and `AboutScreen`.

* **`lib/algorithms/`**
  * **`LfuEngine`**: Core OS memory simulation engine that steps through a page reference string for a given frame count, `LfuVariant`, and aging interval, producing the list of `SimulationStep` snapshots.
  * **`AppPageGenerator` / `AppPagePreset`**: Provides curated workload presets, custom sequence parsing, and randomized app/page reference generators.

* **`lib/bloc/`**
  * **`SimulationBloc`**: Central BLoC managing simulation state, auto-play `Timer` pacing, history log entries, step navigation, and theme mode switching.
  * **`SimulationEvent` & subclasses** (`SectionChanged`, `ThemeModeChanged`, `VariantChanged`, `FrameCountChanged`, `AgingIntervalChanged`, `PresetApplied`, `RandomSequenceGenerated`, `CustomSequenceSubmitted`, `ExplanationModeToggled`, `StepForwardRequested`, `StepBackwardRequested`, `JumpToStepRequested`, `PlayPauseToggled`, `PlaybackSpeedChanged`, `SimulationResetRequested`, `HistoryLogCleared`): Typed events representing every state transition.
  * **`SimulationState`**: Immutable snapshot holding configuration, precomputed steps, `currentStepIndex`, playback status, `historyLog`, `themeMode`, and derived telemetry getters (`hitRatePercent`, `faultRatePercent`, `tieBreakerCount`, `agingCycleCount`, `displayedFrames`).

* **`lib/models/`**
  * **`PageFrame`**: Represents a single physical memory slot (`frameIndex`, `processName`, `frequency`, `loadedAtStep`, `lastUsedStep`, and step flags like `isHitThisStep`, `isInsertedThisStep`, `wasEvictedThisStep`, `wasAgedThisStep`, `isNextVictimCandidate`).
  * **`SimulationStep`**: Captures the state of memory, requested/evicted processes, target frame index, decision reason, and cumulative hit/fault/eviction counts at step `i`.
  * **`HistoryLogEntry`**: Records timestamped audit entries for step evaluations and jumps in the telemetry log.
  * **`LfuVariant`**: Enum defining LFU variants and tie-breaking/aging behavior.

* **`lib/theme/`**
  * **`AppThemeMode`, `NeoPalette`, `NeoColors`, `buildNeoFedoraTheme`, `monoStyle`**: Defines the neo-brutalist color tokens, hard offset shadows, three theme modes (`defaultLime`, `blue`, `pink`), and `Space Grotesk` + `JetBrains Mono` text styles.

* **`lib/screens/`**
  * **`SimulateScreen`**: Responsive simulation workspace combining `ControlSetupPane`, `ExplanationBanner`, `AnimatedFrameStage`, `PageReplacementTable`, and mobile `FloatingPlaybackBar`.
  * **`AnalysisScreen`**: Displays simulation telemetry, hit/fault metrics, tie-breaker/aging counts, and the `EXECUTION HISTORY LOG` with clear support.
  * **`AboutScreen`**: Presents LFU/cache eviction concepts, glossary cards, and open-source attributions/licenses.

* **`lib/widgets/`**
  * **`FedoraDesktopShell`**: Outer neo-brutalist desktop shell with top status bar, title bar, section navigation tabs, top-right theme swatch buttons, and doodle backdrop (`_DoodleBackdropPainter`).
  * **`ControlSetupPane`**: Configures LFU variant, frame capacity, aging interval, presets/custom/random sequences, and desktop playback transport controls.
  * **`ExplanationBanner`**: Explains the current step's decision in plain English or technical mode with `HIT` / `FAULT` status badges.
  * **`AnimatedFrameStage`**: Renders the physical memory frame grid (`F[0]`, `F[1]`, ...) with incoming-page motion (`IN -> target frame`), hit pulse, eviction animation, and `IN:`/`OUT:` chips.
  * **`PageReplacementTable`**: Interactive horizontal trace matrix (`DataTable`) showing frame contents, frequencies, and `HIT`/`FAULT` outcomes across every step.
  * **`FloatingPlaybackBar`**: Mobile bottom transport bar (`RST`, `PREV`, `PLAY/PAUSE`, `NEXT`, step counter) with a collapsible speed slider (`0.5x–4.0x`).
  * **`NeoCard`, `NeoPillButton`, `NeoHighlightedTitle`**: Reusable neo-brutalist containers, hard-shadowed buttons, and highlighter accents.

## Local Development & Deployment
* Install dependencies & analyze
    ```
    flutter pub get
    flutter analyze
    ```
* Run Locally
    ```
    flutter run -d chrome
    ```
* Build & deploy web release
    ```
    flutter build web --release
    firebase deploy --only hosting
    ```
## Authors

* Bargado, Jhadieja D.
* Dominguez, Laurence Jhon A.
* Fuerte, Marvin
* Pere, Joshua Michael