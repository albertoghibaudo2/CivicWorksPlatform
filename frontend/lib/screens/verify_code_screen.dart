import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';

class VerifyCodeScreen extends StatefulWidget {
  const VerifyCodeScreen({super.key});

  @override
  State<VerifyCodeScreen> createState() => _VerifyCodeScreenState();
}

class _VerifyCodeScreenState extends State<VerifyCodeScreen> {
  final _tokenCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Verificar Email")),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Text("Si tienes un código de verificación, ingrésalo aquí."),
            const SizedBox(height: 20),
            TextField(controller: _tokenCtrl, decoration: const InputDecoration(labelText: "Código de Verificación")),
            const SizedBox(height: 20),
            _isLoading ? const CircularProgressIndicator() : ElevatedButton(
              onPressed: () async {
                 if(_tokenCtrl.text.isEmpty) return;
                 setState(() => _isLoading = true);
                 String msg = await Provider.of<AuthService>(context, listen: false).verifyEmail(_tokenCtrl.text);
                 setState(() => _isLoading = false);
                 
                 if(mounted) {
                   ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
                   if(msg.contains("correctamente")) {
                     Navigator.pop(context);
                   }
                 }
              },
              child: const Text("VERIFICAR"),
            )
          ],
        ),
      ),
    );
  }
}
