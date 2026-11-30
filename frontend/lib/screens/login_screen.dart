import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../l10n/app_localizations.dart';
import 'register_screen.dart';
import 'verify_code_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  void _login() {
     Provider.of<AuthService>(context, listen: false).login(emailCtrl.text, passCtrl.text);
  }

  void _handleForgotPassword() {
     showDialog(context: context, builder: (ctx) {
        final emailFieldCtrl = TextEditingController();
        return AlertDialog(
           title: Text(AppLocalizations.of(context).translate('forgotPasswordTitle')),
           content: TextField(controller: emailFieldCtrl, decoration: InputDecoration(labelText: AppLocalizations.of(context).translate('enterEmailToRecover'))),
            actions: [
              TextButton(child: Text(AppLocalizations.of(context).translate('cancel')), onPressed: () => Navigator.pop(ctx)),
              ElevatedButton(child: Text(AppLocalizations.of(context).translate('search')), onPressed: () async {
                final api = Provider.of<ApiService>(context, listen: false);
                final q = await api.getSecurityQuestion(emailFieldCtrl.text);
                Navigator.pop(ctx);
                if (q != null && q.isNotEmpty) {
                   _showSecurityQuestionDialog(emailFieldCtrl.text, q);
                } else {
                   ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).translate('userNotFound'))));
                }
             })
           ],
        );
     });
  }

  void _showSecurityQuestionDialog(String email, String question) {
     showDialog(context: context, builder: (ctx) {
        final answerCtrl = TextEditingController();
        final newPassCtrl = TextEditingController();
        return AlertDialog(
           title: Text(AppLocalizations.of(context).translate('securityQuestion')),
           content: Column(
             mainAxisSize: MainAxisSize.min,
             children: [
                Text(question, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 10),
                 TextField(controller: answerCtrl, decoration: InputDecoration(labelText: AppLocalizations.of(context).translate('yourAnswer'))),
                 TextField(controller: newPassCtrl, obscureText: true, decoration: InputDecoration(labelText: AppLocalizations.of(context).translate('newPassword'))),
             ],
           ),
           actions: [
              TextButton(child: Text(AppLocalizations.of(context).translate('cancel')), onPressed: () => Navigator.pop(ctx)),
              ElevatedButton(child: Text(AppLocalizations.of(context).translate('reset')), onPressed: () async {
                final api = Provider.of<ApiService>(context, listen: false);
                final msg = await api.recoverPasswordWithQuestion(email, answerCtrl.text, newPassCtrl.text);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
             })
           ],
        );
     });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.location_city, size: 80, color: Colors.indigo),
              const SizedBox(height: 20),
               Text(AppLocalizations.of(context).translate('loginTitle'), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 40),
               TextField(controller: emailCtrl, decoration: InputDecoration(labelText: AppLocalizations.of(context).translate('emailLabel'))),
              const SizedBox(height: 16),
               TextField(controller: passCtrl, obscureText: true, decoration: InputDecoration(labelText: AppLocalizations.of(context).translate('passwordLabel'))),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _login,
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(16)),
                   child: Text(AppLocalizations.of(context).translate('loginButton')),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
                 child: Text(AppLocalizations.of(context).translate('createAccount')),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: _handleForgotPassword,
                     child: Text(AppLocalizations.of(context).translate('forgotPassword'), style: const TextStyle(color: Colors.grey)),
                  ),
                  const Text("|", style: TextStyle(color: Colors.grey)),
                  TextButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const VerifyCodeScreen())),
                     child: Text(AppLocalizations.of(context).translate('verifyEmail'), style: const TextStyle(color: Colors.grey)),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
