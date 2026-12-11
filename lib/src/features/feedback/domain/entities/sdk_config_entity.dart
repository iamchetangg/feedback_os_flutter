import 'package:equatable/equatable.dart';

class SdkBoardConfig extends Equatable {
  final bool enabled;

  const SdkBoardConfig({required this.enabled});

  @override
  List<Object?> get props => [enabled];
}

class SdkRoadmapConfig extends Equatable {
  final bool enabled;

  const SdkRoadmapConfig({required this.enabled});

  @override
  List<Object?> get props => [enabled];
}

/// The hosted public board at `<app>.feedbackos.dev`.
///
/// [url] has no identity attached: safe to share. Absent from older servers,
/// in which case the public board is treated as disabled.
class SdkPublicBoardConfig extends Equatable {
  final bool enabled;
  final String? url;

  const SdkPublicBoardConfig({required this.enabled, this.url});

  @override
  List<Object?> get props => [enabled, url];
}

/// Server-side realtime (live notifications) configuration.
///
/// Absent from older servers, in which case realtime is treated as disabled.
class SdkRealtimeConfig extends Equatable {
  final bool enabled;

  const SdkRealtimeConfig({required this.enabled});

  @override
  List<Object?> get props => [enabled];
}

class SdkLimitsConfig extends Equatable {
  final int maxScreenshots;
  final int maxScreenshotBytes;
  final List<String> screenshotTypes;

  const SdkLimitsConfig({
    required this.maxScreenshots,
    required this.maxScreenshotBytes,
    required this.screenshotTypes,
  });

  @override
  List<Object?> get props =>
      [maxScreenshots, maxScreenshotBytes, screenshotTypes];
}

class SdkConfig extends Equatable {
  final String appId;
  final int configVersion;
  final bool enabled;
  final SdkBoardConfig board;
  final SdkRoadmapConfig roadmap;
  final List<String> categories;
  final List<String> statuses;
  final SdkLimitsConfig limits;
  final SdkRealtimeConfig realtime;
  final SdkPublicBoardConfig publicBoard;

  const SdkConfig({
    required this.appId,
    required this.configVersion,
    required this.enabled,
    required this.board,
    required this.roadmap,
    required this.categories,
    required this.statuses,
    required this.limits,
    this.realtime = const SdkRealtimeConfig(enabled: false),
    this.publicBoard = const SdkPublicBoardConfig(enabled: false),
  });

  @override
  List<Object?> get props => [
        appId,
        configVersion,
        enabled,
        board,
        roadmap,
        categories,
        statuses,
        limits,
        realtime,
        publicBoard,
      ];
}
