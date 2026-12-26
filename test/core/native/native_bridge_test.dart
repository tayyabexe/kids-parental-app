import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_cartoon_hub/core/native/native_bridge.dart';
import 'package:kids_cartoon_hub/core/services/models/kiosk.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel(MethodChannelNativeBridge.methodChannelName);
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return switch (call.method) {
        'getMediaVolume' => 0.4,
        'elapsedRealtime' => 123456,
        'bootCount' => 9,
        'getKioskCapabilities' => {
            'isDeviceOwner': false,
            'isLockTaskPermitted': true,
            'sdkInt': 34,
            'manufacturer': 'INFINIX',
          },
        'getStorageSpace' => {'free': 1000, 'total': 5000},
        'generateThumbnail' => true,
        'getVideoDurationMs' => 61000,
        'requestAudioFocus' => false,
        'startLockTask' => true,
        _ => null,
      };
    });
  });

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('typed calls and arguments', () async {
    final b = MethodChannelNativeBridge();
    expect(await b.getMediaVolume(), 0.4);
    expect(await b.elapsedRealtimeMs(), 123456);
    expect(await b.bootCount(), 9);
    final caps = await b.getKioskCapabilities();
    expect(caps.canLockTask, isTrue);
    expect(caps.manufacturer, 'infinix');
    expect(caps.isAggressiveBatteryVendor, isTrue);
    final space = await b.getStorageSpace('/data');
    expect(space!.freeBytes, 1000);
    expect(await b.generateThumbnail('/v.mp4', '/t.jpg', atFraction: 2), isTrue);
    expect(calls.last.arguments['atFraction'], 1.0);
    expect(await b.getVideoDurationMs('/v.mp4'), 61000);
    expect(await b.requestAudioFocus(), isFalse);
    await b.setVolumeCeiling(150);
    expect(calls.last.arguments, {'percent': 100});
    await b.setVolumeCeiling(null);
    expect(calls.last.arguments, {'percent': null});
    await b.setMediaVolume(-1);
    expect(calls.last.arguments, {'fraction': 0.0});
    await b.enterKidsMode(keepScreenOn: false);
    expect(calls.last.method, 'enterKidsMode');
    expect(calls.last.arguments, {'keepScreenOn': false});
    expect(await b.startLockTask(), isTrue);
  });

  test('missing channel falls back to neutral values', () async {
    messenger.setMockMethodCallHandler(channel, null);
    final b = MethodChannelNativeBridge();
    expect(await b.elapsedRealtimeMs(), isNull);
    expect(await b.getMediaVolume(), 1.0);
    expect(await b.getKioskCapabilities(), const KioskCapabilities());
    expect(await b.requestAudioFocus(), isTrue);
    expect(await b.generateThumbnail('a', 'b'), isFalse);
  });

  test('event parsing', () {
    expect((NativeEvent.fromMap({'type': 'volume', 'fraction': 0.5}) as VolumeChangedEvent).fraction, 0.5);
    expect((NativeEvent.fromMap({'type': 'audioFocus', 'change': 'lossTransient'}) as AudioFocusEvent).change,
        AudioFocusChange.lossTransient);
    expect(NativeEvent.fromMap({'type': 'audioFocus', 'change': '??'}), isNull);
    expect(NativeEvent.fromMap('junk'), isNull);
    expect((NativeEvent.fromMap({'type': 'windowFocus', 'hasFocus': true}) as WindowFocusEvent).hasFocus, isTrue);
  });
}
