import 'package:bizos/core/constants/app_images.dart';
import 'package:bizos/core/di/injection.dart';
import 'package:bizos/core/exceptions/auth_exceptions.dart';
import 'package:bizos/core/theme/app_colors.dart';
import 'package:bizos/core/theme/app_theme.dart';
import 'package:bizos/core/utils/app_logger.dart';
import 'package:bizos/features/auth/data/models/user_model.dart';
import 'package:bizos/features/auth/domain/repositories/auth_repository.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:bizos/features/auth/presentation/bloc/auth_event.dart';
import 'package:bizos/features/auth/presentation/screens/auth_onboarding_screen.dart';
import 'package:bizos/features/auth/presentation/screens/login_screen.dart';
import 'package:bizos/features/dashboard/presentation/screens/main_dashboard_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback? onAnimationComplete;
  final bool isWaitingForAuth;

  const SplashScreen({
    super.key,
    this.onAnimationComplete,
    this.isWaitingForAuth = false,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  late final Animation<Offset> _slideAnimation;

  bool _started = false;
  bool _navigationTriggered = false;
  String? _startupError;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.55, curve: Curves.easeOutCubic),
    );

    _scaleAnimation = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.65, curve: Curves.easeOutCubic),
      ),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.05, 0.85, curve: Curves.easeOutCubic),
          ),
        );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _onAnimationCompleted();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_started) return;
    _started = true;

    final disableAnimations =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    if (disableAnimations || widget.isWaitingForAuth) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _controller.value = 1.0;
      });
    } else {
      _controller.forward();
    }
  }

  AuthRepository _authRepository() {
    try {
      return context.read<AuthRepository>();
    } catch (_) {
      if (getIt.isRegistered<AuthRepository>()) {
        return getIt<AuthRepository>();
      }
      rethrow;
    }
  }

  Future<void> _onAnimationCompleted() async {
    if (!mounted || _navigationTriggered) return;

    final onAnimationComplete = widget.onAnimationComplete;
    if (onAnimationComplete != null) {
      onAnimationComplete();
      return;
    }

    if (widget.isWaitingForAuth) return;
    _navigationTriggered = true;

    UserModel? user;
    String? sessionMessage;

    try {
      user = await _authRepository().checkAuthStatus();
    } on SessionExpiredException catch (error) {
      sessionMessage = error.message;
    } on AccountInactiveException {
      sessionMessage = 'Your account is inactive.';
    } on NetworkException {
      _showStartupError('Connect to the internet and try again.');
      return;
    } catch (error) {
      AppLogger.warning('Startup session check failed: $error');
      _showStartupError('Could not open the app. Please try again.');
      return;
    }

    if (!mounted) return;

    final Widget targetScreen;
    if (user != null) {
      context.read<AuthBloc>().add(RestoreUserSessionEvent(user));
      targetScreen = const MainDashboardScreen();
    } else if (sessionMessage != null) {
      targetScreen = LoginScreen(sessionExpiredMessage: sessionMessage);
    } else {
      targetScreen = const AuthOnboardingScreen();
    }

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, animation, secondaryAnimation) => targetScreen,
        transitionsBuilder: (_, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  void _showStartupError(String message) {
    if (!mounted) return;

    setState(() {
      _startupError = message;
      _navigationTriggered = false;
    });
  }

  void _retryStartup() {
    if (_navigationTriggered) return;

    setState(() => _startupError = null);
    _onAnimationCompleted();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final startupError = _startupError;

    return Scaffold(
      backgroundColor: isDark
          ? AppTheme.darkBg
          : AppColors.splashScreenLightBackground,
      body: Center(
        child: startupError != null
            ? Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(startupError, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _retryStartup,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              )
            : SlideTransition(
                position: _slideAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: SizedBox(
                      width: 170,
                      height: 170,
                      child: Image.asset(
                        AppImages.hapticGradientLogo,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                        errorBuilder: (context, error, stackTrace) {
                          return Image.asset(
                            AppImages.vorynGradientLogoOriginal,
                            fit: BoxFit.contain,
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
