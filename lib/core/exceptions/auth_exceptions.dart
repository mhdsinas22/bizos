class AppAuthException implements Exception {
  final String message;
  AppAuthException(this.message);

  @override
  String toString() => message;
}

class UserNotFoundException extends AppAuthException {
  UserNotFoundException([super.message = 'User account not found']);
}

class InvalidPasswordException extends AppAuthException {
  InvalidPasswordException([super.message = 'Incorrect password']);
}

class InvalidCredentialsException extends AppAuthException {
  InvalidCredentialsException([
    super.message = 'Invalid email or password. Please try again.',
  ]);
}

class AccountInactiveException extends AppAuthException {
  AccountInactiveException([
    super.message =
        'Your account has been disabled. Please contact administrator.',
  ]);
}

class UserNotAuthorizedException extends AppAuthException {
  UserNotAuthorizedException([
    super.message = 'You are not authorized to access this application.',
  ]);
}

class NetworkException extends AppAuthException {
  NetworkException([
    super.message = 'No internet connection. Please check your network.',
  ]);
}

class ServerException extends AppAuthException {
  ServerException([super.message = 'Something went wrong. Please try again.']);
}

class SessionExpiredException extends AppAuthException {
  SessionExpiredException([
    super.message = 'Your session has expired. Please log in again.',
  ]);
}

class GoogleSignInCancelledException extends AppAuthException {
  GoogleSignInCancelledException([
    super.message = 'Google sign-in was cancelled.',
  ]);
}

class DuplicateRegistrationException extends AppAuthException {
  DuplicateRegistrationException([
    super.message =
        'An account with these details already exists. Please sign in instead.',
  ]);
}

class EmailAlreadyInUseException extends AppAuthException {
  EmailAlreadyInUseException([
    super.message = 'An account with this email may already exist.',
  ]);
}

class WeakPasswordException extends AppAuthException {
  WeakPasswordException([
    super.message = 'Your password does not meet the requirements.',
  ]);
}

class EmailConfirmationRequiredException extends AppAuthException {
  EmailConfirmationRequiredException([
    super.message =
        'Account created, but immediate sign-in requires disabling "Confirm email" in the Supabase Dashboard under Authentication -> Providers -> Email.',
  ]);
}
