import 'package:flutter/material.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Terms of Service'),
        leading: const BackButton(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: _TermsContent(),
      ),
    );
  }
}

class _TermsContent extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _title(context, 'Terms of Service'),
        _caption(context, 'Last updated: April 2025'),
        const SizedBox(height: 24),
        _body(
          context,
          'By downloading or using 2048 by ainika, you agree to be bound by '
          'these Terms of Service. Please read them carefully.',
        ),
        _section(context, '1. Licence'),
        _body(
          context,
          'ainika.xyz grants you a limited, non-exclusive, non-transferable, '
          'revocable licence to use the app for personal, non-commercial '
          'purposes on a device you own or control.',
        ),
        _section(context, '2. Restrictions'),
        _body(
          context,
          'You agree not to:\n\n'
          '• Reverse-engineer, decompile, or disassemble any part of the app\n'
          '• Use the app for any unlawful purpose\n'
          '• Redistribute, sell, or sub-licence the app or its content\n'
          '• Attempt to extract the source code of the app',
        ),
        _section(context, '3. User Content'),
        _body(
          context,
          'You may upload images from your device to customise tile icons. You '
          'retain full ownership of those images. By uploading them you confirm '
          'you have the right to use them and that they do not infringe any '
          'third-party rights.',
        ),
        _section(context, '4. Intellectual Property'),
        _body(
          context,
          'The app, its original content, features, and functionality are and '
          'will remain the exclusive property of ainika.xyz. The 2048 game '
          'concept is inspired by the original game by Gabriele Cirulli, '
          'released under the MIT licence.',
        ),
        _section(context, '5. Disclaimer of Warranties'),
        _body(
          context,
          'The app is provided on an "AS IS" and "AS AVAILABLE" basis without '
          'warranties of any kind, either express or implied. We do not warrant '
          'that the app will be error-free or uninterrupted.',
        ),
        _section(context, '6. Limitation of Liability'),
        _body(
          context,
          'To the fullest extent permitted by law, ainika.xyz shall not be '
          'liable for any indirect, incidental, special, or consequential '
          'damages arising from your use of the app.',
        ),
        _section(context, '7. Changes to Terms'),
        _body(
          context,
          'We reserve the right to modify these Terms at any time. We will '
          'notify you of significant changes via an in-app update. Continued '
          'use after such changes constitutes your acceptance.',
        ),
        _section(context, '8. Contact'),
        _body(
          context,
          'For questions about these Terms, visit us at https://ainika.xyz',
        ),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _title(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(text, style: Theme.of(context).textTheme.displaySmall),
      );

  Widget _caption(BuildContext context, String text) => Text(
        text,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withAlpha(120),
            ),
      );

  Widget _section(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 8),
        child: Text(
          text,
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
      );

  Widget _body(BuildContext context, String text) => Text(
        text,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withAlpha(180),
              height: 1.6,
            ),
      );
}
