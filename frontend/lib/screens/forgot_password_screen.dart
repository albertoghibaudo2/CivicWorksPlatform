import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Recuperar Contraseña")),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Text("Ingresa tu email para recibir un código de recuperación."),
            const SizedBox(height: 20),
            TextField(controller: _emailCtrl, decoration: const InputDecoration(labelText: "Email")),
            const SizedBox(height: 20),
            _isLoading ? const CircularProgressIndicator() : ElevatedButton(
              onPressed: () async {
                if(_emailCtrl.text.isEmpty) return;
                setState(() => _isLoading = true);
                String msg = await Provider.of<AuthService>(context, listen: false).forgotPassword(_emailCtrl.text);
                setState(() => _isLoading = false);
                
                if(mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
                  // Ideally navigate to a "Reset Password" screen where they enter the code + new password
                  // For simplicity, let's assume they click a link or we provide a screen to enter code
                  Navigator.push(context, MaterialPageRoute(builder: (_) => ResetPasswordScreen(email: _emailCtrl.text)));
                }
              },
              child: const Text("ENVIAR CODIGO"),
            )
          ],
        ),
      ),
    );
  }
}

class ResetPasswordScreen extends StatefulWidget {
  final String email;
  const ResetPasswordScreen({super.key, required this.email});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _tokenCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Restablecer Contraseña")),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Text("Ingresa el código recibido y tu nueva contraseña."),
            const SizedBox(height: 20),
            TextField(controller: _tokenCtrl, decoration: const InputDecoration(labelText: "Código de Verificación")),
            const SizedBox(height: 10),
            TextField(controller: _passCtrl, decoration: const InputDecoration(labelText: "Nueva Contraseña"), obscureText: true),
            const SizedBox(height: 20),
            _isLoading ? const CircularProgressIndicator() : ElevatedButton(
              onPressed: () async {
                 if(_tokenCtrl.text.isEmpty || _passCtrl.text.isEmpty) return;
                 setState(() => _isLoading = true);
                 String msg = await Provider.of<AuthService>(context, listen: false).resetPassword(_tokenCtrl.text, _passCtrl.text);
                 setState(() => _isLoading = false);
                 
                 if(mounted) {
                   ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
                   if(msg.contains("exitosamente")) {
                     Navigator.popUntil(context, (route) => route.isFirst);
                   }
                 }
              },
              child: const Text("CAMBIAR CONTRASEÑA"),
            )
          ],
        ),
      ),
    );
  }
}
