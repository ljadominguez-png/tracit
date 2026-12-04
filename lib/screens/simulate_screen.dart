import 'package:flutter/material.dart';
import '../bloc/simulation_state.dart';
import '../widgets/animated_frame_stage.dart';
import '../widgets/control_setup_pane.dart';
import '../widgets/explanation_banner.dart';
import '../widgets/floating_playback_bar.dart';
import '../widgets/page_replacement_table.dart';

class SimulateScreen extends StatelessWidget {
  const SimulateScreen({super.key, required this.state});

  final SimulationState state;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 980;

        final rightStage = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ExplanationBanner(state: state),
            const SizedBox(height: 14),
            AnimatedFrameStage(state: state),
            const SizedBox(height: 14),
            PageReplacementTable(state: state),
          ],
        );

        // PC / Desktop: Left pane has playback controls; NO bottom floating bar
        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 375,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(14),
                  child: ControlSetupPane(
                    state: state,
                    showPlaybackControls: true,
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(0, 14, 14, 14),
                  child: rightStage,
                ),
              ),
            ],
          );
        }

        // Mobile: Top setup hides playback controls; ONLY bottom floating bar shows
        return Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 112),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ControlSetupPane(
                    state: state,
                    showPlaybackControls: false,
                  ),
                  const SizedBox(height: 14),
                  rightStage,
                ],
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: FloatingPlaybackBar(state: state),
            ),
          ],
        );
      },
    );
  }
}