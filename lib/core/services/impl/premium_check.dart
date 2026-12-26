/// Reads the current Premium status (cached entitlement). Injected into
/// services so they can enforce free-tier limits without depending on the
/// billing implementation.
typedef PremiumCheck = bool Function();
