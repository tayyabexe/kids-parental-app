/// Route paths. Parent routes live under /parent and need the PIN; kids
/// routes live under /kids and are the only ones reachable during a session.
abstract final class Routes {
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const pinSetup = '/pin/setup';
  static const pinGate = '/pin';
  static const home = '/home';

  static const parent = '/parent';
  static const library = '/parent/library';
  static String video(String id) => '/parent/library/$id';
  static const addVideo = '/parent/add';
  static const downloads = '/parent/downloads';
  static const categories = '/parent/categories';
  static const session = '/parent/session';
  static const settings = '/parent/settings';
  static const changePin = '/parent/settings/pin';
  static const profiles = '/parent/settings/profiles';
  static const schedule = '/parent/settings/schedule';
  static const privacy = '/parent/settings/privacy';
  static const reports = '/parent/reports';
  static const paywall = '/parent/premium';
  static const gallery = '/parent/gallery';

  static const kids = '/kids';
  static String kidsCategory(String id) => '/kids/category/$id';
  static String play(String id) => '/kids/play/$id';
  static const timeOver = '/kids/time-over';
  static const kidsExit = '/kids/exit';
}
