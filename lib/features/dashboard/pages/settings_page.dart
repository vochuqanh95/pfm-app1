import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../auth/provider/auth_provider.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _smsController = TextEditingController();
  String? _verificationId;
  bool _linking = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _smsController.dispose();
    super.dispose();
  }

  Future<void> _linkGoogle() async {
    setState(() => _linking = true);
    try {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        return;
      }
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
        accessToken: googleAuth.accessToken,
      );
      await FirebaseAuth.instance.currentUser?.linkWithCredential(credential);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Google account linked.')),
      );
    } on FirebaseAuthException catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to link Google: ${error.message}')),
      );
    } finally {
      if (mounted) {
        setState(() => _linking = false);
      }
    }
  }

  Future<void> _sendResetEmail() async {
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email;
    if (email == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No email associated with account.')),
      );
      return;
    }
    await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Password reset email sent to $email')),
    );
  }

  Future<void> _updatePassword() async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Update password'),
          content: TextField(
            controller: controller,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'New password'),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(controller.text.trim()),
              child: const Text('Update'),
            ),
          ],
        );
      },
    );
    if (result == null || result.isEmpty) return;
    try {
      await FirebaseAuth.instance.currentUser?.updatePassword(result);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password updated.')),
      );
    } on FirebaseAuthException catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update password: ${error.message}')),
      );
    }
  }

  Future<void> _startPhoneVerification() async {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) return;
    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: phone,
      verificationCompleted: (credential) async {
        await FirebaseAuth.instance.currentUser?.linkWithCredential(credential);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Phone linked automatically.')),
          );
        }
      },
      verificationFailed: (error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Verification failed: ${error.message}')),
        );
      },
      codeSent: (verificationId, _) {
        setState(() => _verificationId = verificationId);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('SMS code sent.')), 
        );
      },
      codeAutoRetrievalTimeout: (verificationId) {
        setState(() => _verificationId = verificationId);
      },
    );
  }

  Future<void> _verifySmsCode() async {
    final verificationId = _verificationId;
    if (verificationId == null) return;
    final smsCode = _smsController.text.trim();
    if (smsCode.isEmpty) return;
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      await FirebaseAuth.instance.currentUser?.multiFactor.enroll(
        PhoneMultiFactorGenerator.getAssertion(credential),
        displayName: 'SMS 2FA',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Two-factor SMS enrolled.')),
      );
      setState(() {
        _verificationId = null;
        _smsController.clear();
      });
    } on FirebaseAuthException catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to verify SMS: ${error.message}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final user = authState.asData?.value;
    return Scaffold(
      appBar: AppBar(title: const Text('Security & Accounts')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          ListTile(
            leading: const Icon(Icons.person),
            title: Text(user?.email ?? 'Unknown user'),
            subtitle: const Text('Signed-in account'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.link),
            title: const Text('Link Google account'),
            subtitle: const Text('Enable Google Sign-in'),
            trailing: _linking ? const CircularProgressIndicator() : null,
            onTap: _linking ? null : _linkGoogle,
          ),
          ListTile(
            leading: const Icon(Icons.email),
            title: const Text('Send password reset email'),
            onTap: _sendResetEmail,
          ),
          ListTile(
            leading: const Icon(Icons.lock),
            title: const Text('Update password'),
            onTap: _updatePassword,
          ),
          const Divider(),
          Text('Phone & 2FA', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          TextField(
            controller: _phoneController,
            decoration: const InputDecoration(
              labelText: 'Phone number',
              helperText: '+84...',
            ),
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _startPhoneVerification,
            child: const Text('Send OTP'),
          ),
          if (_verificationId != null) ...<Widget>[
            const SizedBox(height: 12),
            TextField(
              controller: _smsController,
              decoration: const InputDecoration(labelText: 'SMS code'),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _verifySmsCode,
              child: const Text('Verify & enable 2FA'),
            ),
          ],
        ],
      ),
    );
  }
}
