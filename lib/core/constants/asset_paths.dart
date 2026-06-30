/// Centralized asset path references.
class AssetPaths {
  AssetPaths._();

  // ── Brand (MetaLabs Tech, sourced from metalabstech.com) ──
  static const String _brandBase = 'assets/brand';

  /// Horizontal lockup: hex mark + "MetaLabs Tech" wordmark + tagline.
  static const String brandLogo = '$_brandBase/metalabs-logo.png';

  /// Full stacked logo with the tagline (best for splash / login).
  static const String brandLogoFull = '$_brandBase/metalabs-logo-full.png';

  /// Standalone hexagonal brand mark.
  static const String brandMark = '$_brandBase/metalabs-mark.png';

  // ── Images ──
  static const String _imagesBase = 'assets/images';
  static const String logo = '$_imagesBase/logo.png';
  static const String logoLight = '$_imagesBase/logo_light.png';
  static const String placeholder = '$_imagesBase/placeholder.png';
  static const String onboarding1 = '$_imagesBase/onboarding_1.png';
  static const String onboarding2 = '$_imagesBase/onboarding_2.png';

  // ── Icons ──
  static const String _iconsBase = 'assets/icons';
  static const String icGoogle = '$_iconsBase/ic_google.svg';
  static const String icMicrosoft = '$_iconsBase/ic_microsoft.svg';

  // ── Lottie / Animations ──
  static const String _animationsBase = 'assets/animations';
  static const String animLoading = '$_animationsBase/loading.json';
  static const String animSuccess = '$_animationsBase/success.json';
  static const String animEmpty = '$_animationsBase/empty.json';
}
