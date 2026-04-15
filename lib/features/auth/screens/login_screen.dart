import 'package:flutter/material.dart';
import '../../../common/widgets/tingting_button.dart';

import 'email_login_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  int _bellTapCount = 0;
  DateTime? _lastTapTime;

  void _handleBellTap() {
    final now = DateTime.now();
    if (_lastTapTime == null || now.difference(_lastTapTime!) > const Duration(seconds: 1)) {
      _bellTapCount = 1;
    } else {
      _bellTapCount++;
    }
    _lastTapTime = now;

    if (_bellTapCount >= 5) {
      _bellTapCount = 0;
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const EmailLoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // Background Resonance Pattern
            Positioned(
              top: -MediaQuery.of(context).size.height * 0.1,
              left: -MediaQuery.of(context).size.width * 0.1,
              child: Container(
                width: MediaQuery.of(context).size.width * 0.6,
                height: MediaQuery.of(context).size.height * 0.6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.08),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.7],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -MediaQuery.of(context).size.height * 0.2,
              right: -MediaQuery.of(context).size.width * 0.1,
              child: Container(
                width: MediaQuery.of(context).size.width * 0.8,
                height: MediaQuery.of(context).size.height * 0.8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.08),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.7],
                  ),
                ),
              ),
            ),
            
            // Main Content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Brand Identity
                  GestureDetector(
                    onTap: _handleBellTap,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        Icons.notifications_active,
                        color: Theme.of(context).colorScheme.primary,
                        size: 48,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'TingTing',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      fontSize: 48,
                      letterSpacing: -1.0,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Kết nối yêu thương, sưởi ấm không gian sống.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 64),

                  // Visual Component: Two Bells / Connection
                  // Since we don't have the Google images locally yet, we'll use placeholder icons matching the UI
                  SizedBox(
                    height: 140,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Rings
                        Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.05), width: 2),
                          ),
                        ),
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1), width: 2),
                          ),
                        ),
                        
                        // Connection Line
                        Container(
                          width: 48,
                          height: 2,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Theme.of(context).colorScheme.primary, Theme.of(context).colorScheme.secondary],
                            ),
                          ),
                        ),

                        // Bell 1
                        Positioned(
                          left: MediaQuery.of(context).size.width * 0.15,
                          child: Transform.rotate(
                            angle: -0.1,
                            child: Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.1)),
                              ),
                              child: Center(
                                child: Icon(Icons.notifications, color: Theme.of(context).colorScheme.primaryContainer, size: 40),
                              ),
                            ),
                          ),
                        ),

                        // Bell 2
                        Positioned(
                          right: MediaQuery.of(context).size.width * 0.15,
                          child: Transform.rotate(
                            angle: 0.1,
                            child: Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.secondaryContainer,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.1)),
                              ),
                              child: Center(
                                child: Icon(Icons.notifications, color: Theme.of(context).colorScheme.onSecondaryContainer, size: 40),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 64),

                  // Actions
                  TingTingButton(
                    text: 'Đăng nhập với Google',
                    type: TingTingButtonType.outline,
                    icon: Icons.g_mobiledata, // Placeholder for google logo
                    onPressed: () {
                      Navigator.pushReplacementNamed(context, '/profile_setup');
                    },
                  ),
                  
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24.0),
                    child: Row(
                      children: [
                        Expanded(child: Container(height: 1, color: Theme.of(context).colorScheme.surfaceContainerHighest)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Text(
                            'Hoặc',
                            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
                            ),
                          ),
                        ),
                        Expanded(child: Container(height: 1, color: Theme.of(context).colorScheme.surfaceContainerHighest)),
                      ],
                    ),
                  ),

                  TingTingButton(
                    text: 'Tìm hiểu thêm về TingTing',
                    type: TingTingButtonType.text,
                    onPressed: () {},
                  ),
                ],
              ),
            ),

            // Footer
            Positioned(
              bottom: 24,
              left: 32,
              right: 32,
              child: RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                  children: [
                    const TextSpan(text: 'Bằng cách tham gia '),
                    TextSpan(
                      text: 'TingTing',
                      style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold),
                    ),
                    const TextSpan(text: ', bạn đồng ý với các '),
                    TextSpan(
                      text: 'Chính sách dữ liệu',
                      style: TextStyle(
                        decoration: TextDecoration.underline,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const TextSpan(text: ' của chúng tôi.'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
