import 'package:equatable/equatable.dart';
import 'lfu_variant.dart';

class HistoryLogEntry extends Equatable {
  const HistoryLogEntry({
    required this.id,
    required this.timestamp,
    required this.stepNumber,
    required this.variant,
    required this.requestedProcess,
    required this.isHit,
    required this.frameIndex,
    this.evictedProcess,
    required this.detail,
  });

  final String id;
  final DateTime timestamp;
  final int stepNumber;
  final LfuVariant variant;
  final String requestedProcess;
  final bool isHit;
  final int frameIndex;
  final String? evictedProcess;
  final String detail;

  @override
  List<Object?> get props => [
        id,
        timestamp,
        stepNumber,
        variant,
        requestedProcess,
        isHit,
        frameIndex,
        evictedProcess,
        detail,
      ];
}