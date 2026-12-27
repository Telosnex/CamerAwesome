import 'dart:async';

import 'package:camerawesome/camerawesome_plugin.dart';
import 'package:camerawesome/pigeon.dart';
import 'package:camerawesome/src/orchestrator/camera_context.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _channel = 'dev.flutter.pigeon.CameraInterface.takePhoto';

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  late Completer<List<Object?>> reply;
  late Completer<void> sent;
  late List<MediaCapture> settled;
  late CameraContext cameraContext;
  late PhotoCameraState state;

  setUp(() {
    reply = Completer();
    sent = Completer();
    settled = [];
    messenger.setMockMessageHandler(_channel, (_) async {
      sent.complete();
      return CameraInterface.codec.encodeMessage(await reply.future);
    });
    final sensor = Sensor.position(SensorPosition.back);
    cameraContext = CameraContext.create(
      SensorConfig.single(sensor: sensor),
      initialCaptureMode: CaptureMode.photo,
      saveConfig: SaveConfig.photo(
        pathBuilder: (_) async => SingleCaptureRequest('photo.jpg', sensor),
        onPhotoCaptureSettled: settled.add,
      ),
      exifPreferences: ExifPreferences(saveGPSLocation: false),
      filter: AwesomeFilter.None,
      enablePhysicalButton: false,
    );
    state = PhotoCameraState.from(cameraContext);
  });

  tearDown(() => messenger.setMockMessageHandler(_channel, null));

  // Closes what CameraContext.dispose closes before the platform replies.
  void closeCamera() {
    unawaited(cameraContext.mediaCaptureController.close());
    unawaited(cameraContext.stateController.close());
    unawaited(cameraContext.sensorConfigController.close());
    state.dispose();
  }

  for (final closed in [false, true]) {
    group(closed ? 'after the camera closes' : 'while the camera is open', () {
      Future<void> capture(List<Object?> platformReply) async {
        final photo = state.takePhoto();
        await sent.future;
        if (closed) closeCamera();
        await pumpEventQueue();
        expect(settled, isEmpty, reason: 'the platform is still writing');
        reply.complete(platformReply);
        await photo;
      }

      test('reports a success once', () async {
        await capture([true]);

        expect(settled.single.status, MediaCaptureStatus.success);
        expect(settled.single.captureRequest.path, 'photo.jpg');
      });

      test('reports a failed capture once', () async {
        await capture([false]);

        expect(settled.single.status, MediaCaptureStatus.failure);
        expect(settled.single.captureRequest.path, 'photo.jpg');
      });

      test('reports a platform error once', () async {
        await capture(['capture', 'closed', null]);

        expect(settled.single.status, MediaCaptureStatus.failure);
        expect(settled.single.exception, isA<PlatformException>());
      });
    });
  }
}
