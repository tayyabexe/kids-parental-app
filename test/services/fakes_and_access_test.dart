import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_cartoon_hub/core/services/fakes/fake_backend.dart';
import 'package:kids_cartoon_hub/core/services/fakes/fake_overrides.dart';
import 'package:kids_cartoon_hub/core/services/services.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeBackend backend;
  late ProviderContainer c;

  setUp(() {
    backend = FakeBackend(downloadTick: const Duration(milliseconds: 1));
    c = ProviderContainer(overrides: fakeServiceOverrides(backend: backend));
  });
  tearDown(() {
    c.dispose();
    backend.dispose();
  });

  Future<AppEntry> entry() async {
    for (var i = 0; i < 50; i++) {
      final v = c.read(appEntryProvider);
      if (v.hasValue) return v.requireValue;
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    throw StateError('appEntry never resolved');
  }

  test('first launch: onboarding -> PIN setup -> home, PIN unlocks parent',
      () async {
    c.listen(appEntryProvider, (_, _) {});
    expect(await entry(), AppEntry.onboarding);
    await c.read(onboardingCompleteProvider.notifier).complete();
    expect(await entry(), AppEntry.pinSetup);
    await c.read(authNotifierProvider.notifier).setupPin(pin: '24680');
    expect(await entry(), AppEntry.home);
    expect(c.read(parentUnlockedProvider), isTrue);
    c.read(authNotifierProvider.notifier).signOut();
    expect(c.read(parentUnlockedProvider), isFalse);
    expect(await c.read(authNotifierProvider.notifier).verifyPin('11111'), isFalse);
    expect(c.read(parentUnlockedProvider), isFalse);
    expect(await c.read(authNotifierProvider.notifier).verifyPin('24680'), isTrue);
    expect(c.read(parentUnlockedProvider), isTrue);
  });

  test('starting kids mode locks the parent area and routes to kids', () async {
    c.listen(appEntryProvider, (_, _) {});
    c.listen(parentSessionProvider, (_, _) {});
    await c.read(onboardingCompleteProvider.notifier).complete();
    await c.read(authNotifierProvider.notifier).setupPin(pin: '1234');
    expect(c.read(parentUnlockedProvider), isTrue);
    await c.read(sessionServiceProvider).start(const SessionConfig(
        duration: Duration(minutes: 20), maxVolumePercent: 30));
    expect(await entry(), AppEntry.kidsMode);
    expect(c.read(parentUnlockedProvider), isFalse);
    await c.read(sessionServiceProvider).end();
    expect(await entry(), AppEntry.home);
  });

  test('fake add-from-URL flow reaches the kids catalog', () async {
    final content = c.read(contentServiceProvider);
    expect(await content.checkUrl('https://youtu.be/x'), isA<UrlCheckYouTube>());
    final r = await content.checkUrl('https://cdn.example.com/happy_song.mp4')
        as UrlCheckDirectMedia;
    expect(r.suggestedTitle, 'Happy song');
    final v = await content.addFromUrl(r, categoryId: 'comedy');
    final done = await c
        .read(downloadServiceProvider)
        .watchForVideo(v.id)
        .firstWhere((d) => d?.status == DownloadStatus.completed);
    expect(done!.progress, 1);
    final cat = await c.read(catalogServiceProvider).watchCatalog().first;
    expect(cat.all.single.title, 'Happy song');
  });

  test('fake premium purchase lifts limits', () async {
    final billing = c.read(billingServiceProvider);
    expect(billing.current.isPremium, isFalse);
    expect(() => c.read(contentServiceProvider).createCategory('Dinos'),
        throwsA(isA<PremiumRequiredException>()));
    await billing.buy(ProductIds.yearly);
    expect(billing.current.isPremium, isTrue);
    expect(billing.current.flow, PurchaseFlowStatus.purchased);
    expect((await c.read(contentServiceProvider).createCategory('Dinos')).name, 'Dinos');
  });
}
