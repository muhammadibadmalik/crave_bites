import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import 'features/auth/data/datasources/auth_remote_data_source.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/domain/usecases/check_email_verified.dart';
import 'features/auth/domain/usecases/get_current_user.dart';
import 'features/auth/domain/usecases/request_rider_code.dart';
import 'features/auth/domain/usecases/restore_session.dart';
import 'features/auth/domain/usecases/send_email_verification.dart';
import 'features/auth/domain/usecases/send_password_reset.dart';
import 'features/auth/domain/usecases/sign_in_with_email.dart';
import 'features/auth/domain/usecases/sign_in_with_google.dart';
import 'features/auth/domain/usecases/sign_out.dart';
import 'features/auth/domain/usecases/sign_up_with_email.dart';
import 'features/auth/domain/usecases/verify_rider_code.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/rider/data/repositories/firebase_rider_repository.dart';
import 'features/rider/domain/repositories/rider_repository.dart';
import 'shop/providers/app_state.dart';
import 'shop/providers/cart_provider.dart';
import 'shop/providers/menu_provider.dart';

/// Dependency wiring in one place: data source -> repository -> use cases -> provider.
/// Call after Firebase.initializeApp().
List<SingleChildWidget> buildProviders() {
  final AuthRemoteDataSource remote = FirebaseAuthRemoteDataSource();
  final AuthRepository repository = AuthRepositoryImpl(remote);

  return [
    ChangeNotifierProvider<AuthProvider>(
      create: (_) => AuthProvider(
        signInWithEmail: SignInWithEmail(repository),
        signInWithGoogle: SignInWithGoogle(repository),
        signUpWithEmail: SignUpWithEmail(repository),
        sendPasswordReset: SendPasswordReset(repository),
        sendEmailVerification: SendEmailVerification(repository),
        checkEmailVerified: CheckEmailVerified(repository),
        requestRiderCode: RequestRiderCode(repository),
        verifyRiderCode: VerifyRiderCode(repository),
        restoreSession: RestoreSession(repository),
        signOut: SignOut(repository),
        getCurrentUser: GetCurrentUser(repository),
      ),
    ),
    // Module B (Maryam): shop state
    ChangeNotifierProvider<CartProvider>(create: (_) => CartProvider()),
    ChangeNotifierProvider<AppState>(create: (_) => AppState()),
    ChangeNotifierProvider<MenuProvider>(create: (_) => MenuProvider()),
    Provider<RiderRepository>(create: (_) => FirebaseRiderRepository()),
  ];
}
