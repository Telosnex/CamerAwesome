import 'package:camerawesome/camerawesome_plugin.dart';
import 'package:camerawesome/pigeon.dart';
import 'package:camerawesome/src/orchestrator/file/builder/capture_request_builder.dart';

typedef CaptureRequestBuilder =
    Future<CaptureRequest> Function(List<Sensor> sensors);

/// Receives the final result of a photo capture.
typedef OnPhotoCaptureSettled = void Function(MediaCapture capture);

class SaveConfig {
  final CaptureRequestBuilder? photoPathBuilder;
  final CaptureRequestBuilder? videoPathBuilder;
  final List<CaptureMode> captureModes;
  final CaptureMode initialCaptureMode;
  final VideoOptions? videoOptions;
  final bool mirrorFrontCamera;

  /// Called once for each photo capture sent to the platform, after the
  /// platform replies and any filter is applied. The status is success or
  /// failure.
  ///
  /// This is also called after the camera widget is disposed, when
  /// [CameraState.captureState$] no longer reports results. Use it to release
  /// the files of a capture that nobody is waiting for.
  ///
  /// With one sensor, the platform no longer writes the file at this point.
  /// With multiple sensors, iOS can reply before every file is written.
  final OnPhotoCaptureSettled? onPhotoCaptureSettled;

  /// Choose if you want to persist user location in image metadata or not
  final ExifPreferences? exifPreferences;

  SaveConfig._({
    this.photoPathBuilder,
    this.videoPathBuilder,
    required this.captureModes,
    required this.initialCaptureMode,
    this.videoOptions,
    this.exifPreferences,
    this.onPhotoCaptureSettled,
    required this.mirrorFrontCamera,
  });

  /// You only want to take photos
  SaveConfig.photo({
    CaptureRequestBuilder? pathBuilder,
    ExifPreferences? exifPreferences,
    OnPhotoCaptureSettled? onPhotoCaptureSettled,
    bool mirrorFrontCamera = false,
  }) : this._(
         photoPathBuilder:
             pathBuilder ??
             (sensors) => AwesomeCaptureRequestBuilder().build(
               captureMode: CaptureMode.photo,
               sensors: sensors,
             ),
         captureModes: [CaptureMode.photo],
         initialCaptureMode: CaptureMode.photo,
         exifPreferences: exifPreferences,
         onPhotoCaptureSettled: onPhotoCaptureSettled,
         mirrorFrontCamera: mirrorFrontCamera,
       );

  /// You only want to take videos
  SaveConfig.video({
    CaptureRequestBuilder? pathBuilder,
    VideoOptions? videoOptions,
    bool mirrorFrontCamera = false,
  }) : this._(
         videoPathBuilder:
             pathBuilder ??
             (sensors) => AwesomeCaptureRequestBuilder().build(
               captureMode: CaptureMode.video,
               sensors: sensors,
             ),
         captureModes: [CaptureMode.video],
         initialCaptureMode: CaptureMode.video,
         videoOptions: videoOptions,
         mirrorFrontCamera: mirrorFrontCamera,
       );

  /// You want to be able to take both photos and videos
  SaveConfig.photoAndVideo({
    CaptureRequestBuilder? photoPathBuilder,
    CaptureRequestBuilder? videoPathBuilder,
    CaptureMode initialCaptureMode = CaptureMode.photo,
    VideoOptions? videoOptions,
    ExifPreferences? exifPreferences,
    OnPhotoCaptureSettled? onPhotoCaptureSettled,
    bool mirrorFrontCamera = false,
  }) : this._(
         photoPathBuilder:
             photoPathBuilder ??
             (sensors) => AwesomeCaptureRequestBuilder().build(
               captureMode: CaptureMode.photo,
               sensors: sensors,
             ),
         videoPathBuilder:
             videoPathBuilder ??
             (sensors) => AwesomeCaptureRequestBuilder().build(
               captureMode: CaptureMode.video,
               sensors: sensors,
             ),
         captureModes: [CaptureMode.photo, CaptureMode.video],
         initialCaptureMode: initialCaptureMode,
         videoOptions: videoOptions,
         exifPreferences: exifPreferences,
         onPhotoCaptureSettled: onPhotoCaptureSettled,
         mirrorFrontCamera: mirrorFrontCamera,
       );
}
