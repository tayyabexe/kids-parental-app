/// Barrel for the core service contract. Screens import only this file.
/// See docs/SERVICE_CONTRACT.md.
library;

export '../../features/auth/data/parent_security_service.dart'
    show
        ParentSecurityService,
        PinVerifyResult,
        PinVerifySuccess,
        PinVerifyIncorrect,
        PinVerifyLockedOut,
        PinHasher,
        SecurityClock,
        WallSecurityClock;
export '../../features/auth/presentation/auth_notifier.dart';
export '../native/native_bridge.dart' show NativeBridge, NativeEvent;
export 'billing_service.dart';
export 'catalog_service.dart';
export 'content_service.dart';
export 'download_service.dart';
export 'kiosk_service.dart';
export 'models/billing.dart';
export 'models/child_profile.dart';
export 'models/download_item.dart';
export 'models/errors.dart';
export 'models/kids_catalog.dart';
export 'models/kiosk.dart';
export 'models/parent_settings.dart';
export 'models/reports.dart';
export 'models/session_state.dart';
export 'models/storage_stats.dart';
export 'models/url_check_result.dart';
export 'models/video_item.dart';
export 'parent_access.dart';
export 'playback_service.dart';
export 'profiles_service.dart';
export 'providers.dart';
export 'reports_service.dart';
export 'session_service.dart';
export 'settings_service.dart';
