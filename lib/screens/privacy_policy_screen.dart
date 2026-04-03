import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy Policy'),
        leading: const BackButton(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: _PolicyContent(),
      ),
    );
  }
}

class _PolicyContent extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _title(context, 'Privacy Policy'),
        _caption(context, 'Last updated: April 2025'),
        const SizedBox(height: 24),
        _body(
          context,
          '2048 by ainika is built as a local, offline game. This page informs '
          'you of our policies regarding the collection, use, and disclosure of '
          'information when you use our app.',
        ),
        _section(context, '1. No Personal Data Collected'),
        _body(
          context,
          'We do not collect, transmit, or store any personal information. The '
          'game does not require an internet connection and does not communicate '
          'with any external servers.',
        ),
        _section(context, '2. Local Storage'),
        _body(
          context,
          'The app stores the following data locally on your device only:\n\n'
          '• Your best score\n'
          '• Theme preference (Light / Dark / System)\n'
          '• Background colour preference\n'
          '• Custom tile images you choose from your photo library\n\n'
          'This data never leaves your device and is deleted when you uninstall '
          'the app.',
        ),
        _section(context, '3. Photo Library Access'),
        _body(
          context,
          'The app may request access to your photo library solely to allow you '
          'to personalise tile icons. Selected images are copied to the app\'s '
          'private storage on your device. We do not access, read, or transmit '
          'any other photos.',
        ),
        _section(context, '4. No Analytics or Tracking'),
        _body(
          context,
          'We do not use any third-party analytics, advertising, or tracking '
          'services. No usage data, crash reports, or device identifiers are '
          'collected.',
        ),
        _section(context, '5. Children\'s Privacy'),
        _body(
          context,
          'This app does not collect any data from any users, including children '
          'under the age of 13. It is safe for all ages.',
        ),
        _section(context, '6. Changes to This Policy'),
        _body(
          context,
          'We may update this Privacy Policy from time to time. Changes will be '
          'reflected in the app with an updated date. Continued use of the app '
          'after any changes constitutes acceptance of the new policy.',
        ),
        _section(context, '7. Contact Us'),
        _body(
          context,
          'If you have questions about this Privacy Policy, please visit us at '
          'https://ainika.xyz',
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
