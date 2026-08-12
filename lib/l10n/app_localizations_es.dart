// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'App';

  @override
  String get retryLabel => 'Reintentar';

  @override
  String get errorGeneric => 'Algo salió mal.';

  @override
  String get errorNetwork => 'Sin conexión a internet.';

  @override
  String get emptyState => 'Todavía no hay nada aquí.';

  @override
  String get loading => 'Cargando…';

  @override
  String get loginTitle => 'Iniciar sesión';

  @override
  String get loginGoogleButton => 'Continuar con Google';

  @override
  String get loginAppleButton => 'Continuar con Apple';

  @override
  String get loginEmailButton => 'Iniciar sesión con email';

  @override
  String get loginEmailLabel => 'Email';

  @override
  String get loginPasswordLabel => 'Contraseña';

  @override
  String get loginSubmitButton => 'Iniciar sesión';

  @override
  String get validationRequired => 'Este campo es obligatorio.';

  @override
  String get validationEmail => 'Introduce una dirección de email válida.';

  @override
  String validationMinLength(int min) {
    return 'Debe tener al menos $min caracteres.';
  }

  @override
  String get offlineBanner => 'Sin conexión.';
}
