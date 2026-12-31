import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Asks for an email address and sends a password reset link to it.
class ResetPasswordDialog extends StatefulWidget {
  final String initialEmail;
  final Future<void> Function(String email) onSend;

  const ResetPasswordDialog({
    super.key,
    this.initialEmail = '',
    required this.onSend,
  });

  @override
  State<ResetPasswordDialog> createState() => _ResetPasswordDialogState();
}

class _ResetPasswordDialogState extends State<ResetPasswordDialog> {
  late final _email = TextEditingController(text: widget.initialEmail);
  bool _sending = false;
  bool _sent = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending) return;
    final email = _email.text.trim();
    if (!email.contains('@')) {
      setState(() => _error = 'Enter your email address');
      return;
    }

    setState(() {
      _sending = true;
      _error = null;
    });
    String? error;
    try {
      await widget.onSend(email);
    } on FirebaseAuthException catch (e) {
      error = switch (e.code) {
        // Don't reveal whether an account exists for this address.
        'user-not-found' => null,
        'invalid-email' => 'Enter a valid email address',
        'too-many-requests' => 'Too many attempts. Please try again later.',
        _ => "Couldn't send the email. Please try again.",
      };
    } catch (_) {
      error = "Couldn't send the email. Please try again.";
    }
    if (!mounted) return;
    setState(() {
      _sending = false;
      _error = error;
      _sent = error == null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_sent) {
      return AlertDialog(
        title: const Text('Check your email'),
        content: Text(
          'If ${_email.text.trim()} has an account, a link to reset the '
          'password is on its way. Check your spam folder too.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      );
    }

    return AlertDialog(
      title: const Text('Reset password'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("We'll email you a link to choose a new password."),
          const SizedBox(height: 16),
          TextField(
            controller: _email,
            autofocus: true,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            onSubmitted: (_) => _send(),
            decoration: InputDecoration(
              labelText: 'Email',
              errorText: _error,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _sending ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _sending ? null : _send,
          child: Text(_sending ? 'Sending...' : 'Send link'),
        ),
      ],
    );
  }
}
