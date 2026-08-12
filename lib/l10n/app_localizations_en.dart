// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'App';

  @override
  String get retryLabel => 'Retry';

  @override
  String get errorGeneric => 'Something went wrong.';

  @override
  String get errorNetwork => 'No internet connection.';

  @override
  String get emptyState => 'Nothing here yet.';

  @override
  String get loading => 'Loading…';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginGoogleButton => 'Continue with Google';

  @override
  String get loginAppleButton => 'Continue with Apple';

  @override
  String get loginEmailButton => 'Sign in with email';

  @override
  String get loginEmailLabel => 'Email';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginSubmitButton => 'Sign in';

  @override
  String get validationRequired => 'This field is required.';

  @override
  String get validationEmail => 'Enter a valid email address.';

  @override
  String validationMinLength(int min) {
    return 'Must be at least $min characters.';
  }

  @override
  String get offlineBanner => 'You are offline.';
}
