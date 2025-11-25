import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/text_styles.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_text_field.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reset Password')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text('Enter your email to receive reset link', style: AppTextStyles.bodyLarge),
            const SizedBox(height: 20),
            const CustomTextField(label: 'Email', hint: 'Enter your email'),
            const SizedBox(height: 20),
            CustomButton(
              text: 'Send Reset Link',
              onPressed: () => context.pop(),
              isFullWidth: true,
            ),
          ],
        ),
      ),
    );
  }
}
