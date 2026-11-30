import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../utils/location_data.dart';
import '../utils/argentina_utils.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  String email='', pass='', name='', addr='', _dni='', _cuit='';
  bool isCompany = false;
  
  String selectedCountry = "Argentina";
  String? selectedProv;
  String? selectedLoc;
  List<String> _localityOptions = [];
  bool _isLoadingLocalities = false;

  void _onProvinceChanged(String? prov) async {
    setState(() {
      selectedProv = prov;
      selectedLoc = null;
      _localityOptions = LocationData.localities[prov] ?? [];
    });

    if (prov != null) {
      setState(() => _isLoadingLocalities = true);
      try {
        final api = Provider.of<ApiService>(context, listen: false);
        final dynamicLocalities = await api.getLocalities(prov);
        if (dynamicLocalities.isNotEmpty && mounted) {
          final names = dynamicLocalities.map((e) => e['name']?.toString() ?? '').where((n) => n.isNotEmpty).toList();
          final merged = Set<String>.from(_localityOptions)..addAll(names);
          setState(() {
            _localityOptions = merged.toList()..sort();
          });
        }
      } catch (_) {}
      if (mounted) setState(() => _isLoadingLocalities = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Registro de Usuario")),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            SwitchListTile(
              title: const Text("¿Registrarse como Empresa?"),
              subtitle: const Text("Para ejecutar y presupuestar obras públicas"),
              value: isCompany,
              onChanged: (v) => setState(() => isCompany = v),
            ),
            const Divider(),
            TextFormField(
              decoration: InputDecoration(
                labelText: isCompany ? "Nombre de la Empresa" : "Nombre Completo",
                prefixIcon: Icon(isCompany ? Icons.business : Icons.person_outline),
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? "El nombre es obligatorio" : null,
              onSaved: (v) => name=v!.trim(),
            ),
            const SizedBox(height: 12),
            TextFormField(
              decoration: const InputDecoration(
                labelText: "Email",
                prefixIcon: Icon(Icons.email_outlined),
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return "El email es obligatorio";
                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(v.trim())) return "Formato de email inválido";
                return null;
              },
              onSaved: (v) => email=v!.trim(),
            ),
            const SizedBox(height: 12),
            TextFormField(
              decoration: const InputDecoration(
                labelText: "Contraseña",
                prefixIcon: Icon(Icons.lock_outline),
              ),
              obscureText: true,
              validator: (v) => (v == null || v.length < 6) ? "Mínimo 6 caracteres" : null,
              onSaved: (v) => pass=v!,
            ),
            const SizedBox(height: 20),
            const Text("Ubicación en Argentina (Censo INDEC)", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              isExpanded: true,
              value: selectedCountry,
              decoration: const InputDecoration(labelText: "País"),
              items: LocationData.countries.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() { selectedCountry = v!; selectedProv = null; selectedLoc = null; _localityOptions = []; }),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: selectedProv,
              decoration: const InputDecoration(labelText: "Provincia *"),
              items: (LocationData.provinces[selectedCountry] ?? []).map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
              validator: (v) => (v == null || v.isEmpty) ? "Seleccione una provincia" : null,
              onChanged: _onProvinceChanged,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: _localityOptions.contains(selectedLoc) ? selectedLoc : null,
              decoration: InputDecoration(
                labelText: "Localidad / Municipio (Censo 2022) *",
                helperText: _isLoadingLocalities ? "Cargando localidades de la provincia..." : null,
              ),
              items: _localityOptions.map((l) => DropdownMenuItem<String>(value: l, child: Text(l))).toList(),
              validator: (v) => (v == null || v.isEmpty) ? "Seleccione una localidad" : null,
              onChanged: (v) => setState(() => selectedLoc = v),
            ),
            const SizedBox(height: 12),
            TextFormField(
              decoration: const InputDecoration(
                labelText: "Domicilio (Calle y Altura) *",
                prefixIcon: Icon(Icons.home_outlined),
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? "El domicilio es obligatorio" : null,
              onSaved: (v) => addr=v!.trim(),
            ),
            const SizedBox(height: 12),
            // DNI / CUIT Fields
            if (!isCompany)
               TextFormField(
                 decoration: const InputDecoration(
                   labelText: "DNI",
                   hintText: "Ej: 34567890 (sin puntos)",
                   prefixIcon: Icon(Icons.credit_card),
                 ),
                 keyboardType: TextInputType.number,
                 validator: (v) {
                   if (v == null || v.trim().isEmpty) return "El DNI es obligatorio";
                   if (!ArgentinaUtils.isValidDni(v)) return "DNI inválido (ingrese 7 u 8 dígitos)";
                   return null;
                 },
                 onSaved: (v) => _dni=v!.trim(),
               ),
            if (isCompany)
               TextFormField(
                 decoration: const InputDecoration(
                   labelText: "CUIT (Empresa)",
                   hintText: "Ej: 30-71234567-8",
                   prefixIcon: Icon(Icons.receipt_long),
                 ),
                 validator: (v) {
                   if (v == null || v.trim().isEmpty) return "El CUIT es obligatorio";
                   if (!ArgentinaUtils.isValidCuit(v)) return "CUIT inválido. Verifique formato y dígito.";
                   return null;
                 },
                 onSaved: (v) => _cuit=v!.trim(),
               ),
            
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: Colors.indigo.shade800,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                if(_formKey.currentState!.validate()){
                  if(selectedLoc == null) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Debes seleccionar una localidad")));
                    return;
                  }
                  _formKey.currentState!.save();
                  final data = {
                      'email': email, 'password': pass, 'fullName': name,
                      'country': selectedCountry, 'province': selectedProv, 'locality': selectedLoc, 'address': addr,
                      'role': isCompany ? 'COMPANY' : 'CITIZEN'
                  };
                  if(!isCompany) data['dni'] = _dni;
                  if(isCompany) data['cuit'] = _cuit;

                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Registrando usuario...")));
                  bool ok = await Provider.of<AuthService>(context, listen: false).register(data);
                  if(ok && mounted) {
                     showDialog(context: context, builder: (_) => AlertDialog(
                       title: const Text("Registro Exitoso"),
                       content: const Text("Se ha enviado un correo de verificación. Por favor revisa tu bandeja de entrada."),
                       actions: [TextButton(onPressed: (){ 
                         Navigator.pop(context); // Close dialog
                         Navigator.pop(context); // Close register screen
                       }, child: const Text("OK"))]
                     ));
                  } else {
                     ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Error en el registro. Verifica la conexión al backend.")));
                  }
                }
              },
              child: const Text("REGISTRARSE", style: TextStyle(fontWeight: FontWeight.bold)),
            )
          ],
        ),
      ),
    );
  }
}
