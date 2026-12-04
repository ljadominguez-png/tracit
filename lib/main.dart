import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'bloc/simulation_bloc.dart';
import 'bloc/simulation_event.dart';
import 'bloc/simulation_state.dart';
import 'screens/about_screen.dart';
import 'screens/analysis_screen.dart';
import 'screens/simulate_screen.dart';
import 'theme/neo_brutalist_theme.dart';
import 'widgets/fedora_desktop_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LfuPageStudioApp());
}

class LfuPageStudioApp extends StatelessWidget {
  const LfuPageStudioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SimulationBloc(),
      child: BlocBuilder<SimulationBloc, SimulationState>(
        buildWhen: (prev, curr) => prev.themeMode != curr.themeMode,
        builder: (context, state) {
          return MaterialApp(
            title: 'LFU Page Studio — OS Memory Simulator',
            debugShowCheckedModeBanner: false,
            theme: buildNeoFedoraTheme(state.themeMode),
            home: const _WorkspaceHost(),
          );
        },
      ),
    );
  }
}

class _WorkspaceHost extends StatefulWidget {
  const _WorkspaceHost();

  @override
  State<_WorkspaceHost> createState() => _WorkspaceHostState();
}

class _WorkspaceHostState extends State<_WorkspaceHost> {
  double _zoom = 1.0;

  void _updateZoom(double delta) {
    setState(() {
      _zoom = (_zoom + delta).clamp(0.7, 1.5);
    });
  }

  void _resetZoom() {
    setState(() {
      _zoom = 1.0;
    });
  }

  void _handlePointerSignal(PointerSignalEvent event) {
    if (event is PointerScrollEvent &&
        HardwareKeyboard.instance.isControlPressed) {
      final delta = event.scrollDelta.dy > 0 ? -0.08 : 0.08;
      _updateZoom(delta);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SimulationBloc, SimulationState>(
      builder: (context, state) {
        final bloc = context.read<SimulationBloc>();
        final stepLabel = state.steps.isEmpty
            ? 'STEP 0/0'
            : 'STEP ${state.currentStepIndex + 1}/${state.steps.length}';

        return CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
                bloc.add(const StepForwardRequested()),
            const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
                bloc.add(const StepBackwardRequested()),
            const SingleActivator(LogicalKeyboardKey.space): () =>
                bloc.add(const PlayPauseToggled()),
            const SingleActivator(LogicalKeyboardKey.equal, control: true): () =>
                _updateZoom(0.1),
            const SingleActivator(LogicalKeyboardKey.minus, control: true): () =>
                _updateZoom(-0.1),
            const SingleActivator(LogicalKeyboardKey.digit0, control: true):
                _resetZoom,
          },
          child: Focus(
            autofocus: true,
            child: Listener(
              onPointerSignal: _handlePointerSignal,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Adjust virtual viewport dimensions inversely with _zoom so
                  // scaled content fills the window cleanly without clipping.
                  final scaledWidth = constraints.maxWidth / _zoom;
                  final scaledHeight = constraints.maxHeight / _zoom;

                  return OverflowBox(
                    minWidth: scaledWidth,
                    maxWidth: scaledWidth,
                    minHeight: scaledHeight,
                    maxHeight: scaledHeight,
                    child: Transform.scale(
                      scale: _zoom,
                      alignment: Alignment.center,
                      child: FedoraDesktopShell(
                        activeSection: state.activeSection,
                        onSectionSelected: (section) =>
                            bloc.add(SectionChanged(section)),
                        themeMode: state.themeMode,
                        onThemeModeChanged: (mode) =>
                            bloc.add(ThemeModeChanged(mode)),
                        activeVariantLabel: state.variant.shortLabel,
                        stepBadge: stepLabel,
                        child: IndexedStack(
                          index: state.activeSection.index,
                          children: [
                            SimulateScreen(state: state),
                            AnalysisScreen(state: state),
                            const AboutScreen(),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}