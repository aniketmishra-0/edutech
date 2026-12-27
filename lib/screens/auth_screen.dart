import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../state/app_state.dart';
import '../theme/soft_theme.dart';
import '../widgets/neumorphic.dart';

/// Exact Soft Neumorphic Login / Join flow inspired by the reference Instagram reel.
/// Preserves the identical card geometry, dual shadows, light/dark toggle pill,
/// segmented control, circular biometric emblem with sweeping coral arc,
/// single-field pill input per step, 3-dot coral pill indicator, and circular
/// arrow button with sweeping coral perimeter loading ring.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with TickerProviderStateMixin {
  int _modeIndex = 0; // 0 = Sign in, 1 = Join
  int _step = 0; // Sign in: 0 Email, 1 Password, 2 Success | Join: 0 Name, 1 Email, 2 Password, 3 Success
  bool _isLoading = false;
  bool _isSuccess = false;
  bool _obscurePassword = true;
  String? _errorText;

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _successMaskCtrl = TextEditingController(text: '••••••••••');

  late final AnimationController _orbitCtrl;
  late final AnimationController _submitCtrl;

  @override
  void initState() {
    super.initState();
    _orbitCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5200),
    )..repeat();

    _submitCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() {
            _isLoading = false;
            _isSuccess = true;
          });
        }
      });
  }

  @override
  void dispose() {
    _orbitCtrl.dispose();
    _submitCtrl.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _successMaskCtrl.dispose();
    super.dispose();
  }

  bool get _isJoin => _modeIndex == 1;
  int get _lastInputStep => _isJoin ? 2 : 1;
  int get _activeDotIndex {
    if (_isSuccess) return 2;
    if (_isJoin) return _step.clamp(0, 2);
    return _step.clamp(0, 1);
  }

  double get _emblemProgress {
    if (_isSuccess) return 1.0;
    if (_isLoading) return 0.65 + (_submitCtrl.value * 0.35);
    return _isJoin ? (_step + 1) / 4.0 : (_step + 1) / 3.0;
  }

  void _switchMode(int index) {
    if (index == _modeIndex) return;
    _submitCtrl.reset();
    setState(() {
      _modeIndex = index;
      _step = 0;
      _isLoading = false;
      _isSuccess = false;
      _errorText = null;
    });
  }

  void _goToStep(int target) {
    if (_isLoading) return;
    if (_isSuccess) {
      _submitCtrl.reset();
      setState(() {
        _isSuccess = false;
        _step = target.clamp(0, _lastInputStep);
        _errorText = null;
      });
      return;
    }
    if (target <= _lastInputStep) {
      setState(() {
        _step = target;
        _errorText = null;
      });
    }
  }

  void _handleNext() {
    final app = AppStateScope.of(context);
    if (_isLoading) return;

    if (_isSuccess) {
      app.signIn(
        name: _isJoin ? _nameCtrl.text : null,
        email: _emailCtrl.text.isEmpty ? 'aarav.prep@gmail.com' : _emailCtrl.text,
      );
      return;
    }

    // Validate current field gently
    if (_isJoin) {
      if (_step == 0 && _nameCtrl.text.trim().isEmpty) {
        _nameCtrl.text = 'Aarav Sharma';
      } else if (_step == 1 && !_emailCtrl.text.contains('@')) {
        if (_emailCtrl.text.trim().isEmpty) {
          _emailCtrl.text = 'aarav.prep@gmail.com';
        } else {
          setState(() => _errorText = 'Enter a valid email address');
          return;
        }
      } else if (_step == 2 && _passwordCtrl.text.isEmpty) {
        _passwordCtrl.text = '••••••••••';
      }
    } else {
      if (_step == 0 && !_emailCtrl.text.contains('@')) {
        if (_emailCtrl.text.trim().isEmpty) {
          _emailCtrl.text = 'aarav.prep@gmail.com';
        } else {
          setState(() => _errorText = 'Enter a valid email address');
          return;
        }
      } else if (_step == 1 && _passwordCtrl.text.isEmpty) {
        _passwordCtrl.text = '••••••••••';
      }
    }

    FocusScope.of(context).unfocus();
    setState(() => _errorText = null);

    if (_step < _lastInputStep) {
      setState(() => _step++);
    } else {
      setState(() => _isLoading = true);
      _submitCtrl.forward(from: 0);
    }
  }

  Widget _buildActiveInput() {
    if (_isSuccess) {
      // Keep the last recessed field visible just like the reel's "You're in" screen
      return SoftPillInput(
        key: const ValueKey('success-field'),
        label: 'Password',
        icon: Icons.lock_outline_rounded,
        controller: _successMaskCtrl,
        obscureText: true,
      );
    }

    if (_isJoin && _step == 0) {
      return SoftPillInput(
        key: const ValueKey('join-name'),
        label: 'Full name',
        icon: Icons.person_outline_rounded,
        controller: _nameCtrl,
        hintText: 'Aarav Sharma',
        keyboardType: TextInputType.name,
        textInputAction: TextInputAction.next,
        onSubmitted: (_) => _handleNext(),
        onChanged: (_) => setState(() => _errorText = null),
      );
    }

    final isEmailStep = (_isJoin && _step == 1) || (!_isJoin && _step == 0);
    if (isEmailStep) {
      return SoftPillInput(
        key: ValueKey('email-$_modeIndex'),
        label: 'Email',
        icon: Icons.mail_outline_rounded,
        controller: _emailCtrl,
        hintText: 'you@example.com',
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.next,
        onSubmitted: (_) => _handleNext(),
        onChanged: (_) => setState(() => _errorText = null),
      );
    }

    return SoftPillInput(
      key: ValueKey('password-$_modeIndex'),
      label: 'Password',
      icon: Icons.lock_outline_rounded,
      controller: _passwordCtrl,
      hintText: 'Enter password',
      obscureText: _obscurePassword,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _handleNext(),
      onChanged: (_) => setState(() => _errorText = null),
      suffix: GestureDetector(
        onTap: () => setState(() => _obscurePassword = !_obscurePassword),
        child: Padding(
          padding: const EdgeInsets.only(left: 6),
          child: Icon(
            _obscurePassword
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            size: 17,
            color: SoftPalette.of(context).textMuted,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = SoftPalette.of(context);
    final app = AppStateScope.of(context);

    final title = _isSuccess
        ? "You're in"
        : (_isJoin ? 'Create account' : 'Welcome back');
    final subtitle = _isSuccess
        ? 'Signed in securely · Tap arrow to learn'
        : (_isJoin ? 'It takes ten seconds' : 'Sign in to your space');

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 356),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Top-right floating pill Light/Dark switch (exact match to reel)
                  Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 16, right: 2),
                      child: SoftThemeToggle(
                        isDark: app.isDark,
                        onChanged: (dark) => app.toggleTheme(dark),
                      ),
                    ),
                  ),

                  // Main tall floating Neumorphic Card
                  SoftSurface(
                    width: double.infinity,
                    borderRadius: 38,
                    elevation: 1.25,
                    padding: const EdgeInsets.fromLTRB(26, 24, 26, 26),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Segmented control: Sign in | Join
                        SizedBox(
                          width: 214,
                          child: SoftSegmentedControl(
                            labels: const ['Sign in', 'Join'],
                            selectedIndex: _modeIndex,
                            onChanged: _switchMode,
                            height: 40,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 26),

                        // Recessed circular emblem with sweeping coral arc & fingerprint/checkmark
                        AnimatedBuilder(
                          animation: Listenable.merge([_orbitCtrl, _submitCtrl]),
                          builder: (context, _) {
                            final baseRot = _orbitCtrl.value * math.pi * 2;
                            final stepOffset = _step * (math.pi * 0.55);
                            return SoftEmblem(
                              size: 126,
                              progress: _emblemProgress,
                              isSuccess: _isSuccess,
                              isAnimating: _isLoading,
                              rotation: _isLoading
                                  ? _submitCtrl.value * math.pi * 2.2
                                  : baseRot * 0.12 + stepOffset,
                            );
                          },
                        ),
                        const SizedBox(height: 24),

                        // Heading & Subtitle
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 280),
                          transitionBuilder: (child, anim) => FadeTransition(
                            opacity: anim,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, 0.12),
                                end: Offset.zero,
                              ).animate(anim),
                              child: child,
                            ),
                          ),
                          child: Column(
                            key: ValueKey('$title-$subtitle'),
                            children: [
                              Text(
                                title,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 23,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.7,
                                  color: p.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                subtitle,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w400,
                                  color: p.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),

                        // Single recessed pill input field
                        IgnorePointer(
                          ignoring: _isSuccess || _isLoading,
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 280),
                            transitionBuilder: (child, anim) => FadeTransition(
                              opacity: anim,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0.08, 0),
                                  end: Offset.zero,
                                ).animate(CurvedAnimation(
                                  parent: anim,
                                  curve: Curves.easeOutCubic,
                                )),
                                child: child,
                              ),
                            ),
                            child: _buildActiveInput(),
                          ),
                        ),

                        if (_errorText != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            _errorText!,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: p.accent,
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),

                        // 3-step indicator dots with active elongated coral pill
                        SoftStepDots(
                          count: 3,
                          activeIndex: _activeDotIndex,
                          onTap: _goToStep,
                        ),
                        const SizedBox(height: 14),

                        // Circular next / submit arrow button with sweeping coral ring
                        AnimatedBuilder(
                          animation: _submitCtrl,
                          builder: (context, _) => SoftCircleButton(
                            size: 60,
                            onTap: _handleNext,
                            isLoading: _isLoading,
                            isSuccess: _isSuccess,
                            loadingProgress: _submitCtrl.value,
                          ),
                        ),

                        // On success, show understated enter pill
                        AnimatedSize(
                          duration: const Duration(milliseconds: 260),
                          child: _isSuccess
                              ? Padding(
                                  padding: const EdgeInsets.only(top: 12),
                                  child: GestureDetector(
                                    onTap: _handleNext,
                                    child: Text(
                                      'Enter SoftPrep →',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: p.accent,
                                        letterSpacing: -0.1,
                                      ),
                                    ),
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),
                  // Subtle brand footer outside the card
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: p.accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'SoftPrep · JEE · NEET · SSC · UPSC',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: p.textMuted,
                            letterSpacing: 0.1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
