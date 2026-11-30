import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../utils/location_data.dart';
import '../utils/argentina_utils.dart';

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> initialData;
  const EditProfileScreen({Key? key, required this.initialData}) : super(key: key);

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, dynamic> _formData = {};
  bool _isLoading = false;
  bool _isLoadingLocalities = false;

  List<String> _availableLocalities = [];
  Map<String, dynamic>? _selectedLocalityDemographics;

  // Controllers for date display
  final TextEditingController _dateController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _formData.addAll(widget.initialData);

    // Initial date field setup
    final birthDate = _formData['birthDate'];
    final foundationDate = _formData['foundationDate'];
    if (birthDate != null) {
      _dateController.text = birthDate.toString();
    } else if (foundationDate != null) {
      _dateController.text = foundationDate.toString();
    }

    // Default country
    if (_formData['country'] == null || _formData['country'].toString().isEmpty) {
      _formData['country'] = "Argentina";
    }

    // If province is already selected, fetch localities
    if (_formData['province'] != null && _formData['province'].toString().isNotEmpty) {
      _loadLocalitiesForProvince(_formData['province'].toString(), preselect: _formData['locality']?.toString());
    }
  }

  @override
  void dispose() {
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _loadLocalitiesForProvince(String province, {String? preselect}) async {
    setState(() => _isLoadingLocalities = true);

    // Initial local fallback list
    final fallbackList = LocationData.localities[province] ?? [];
    List<String> loadedList = List.from(fallbackList);

    try {
      final api = Provider.of<ApiService>(context, listen: false);
      final apiLocalities = await api.getLocalities(province);
      if (apiLocalities.isNotEmpty) {
        final apiNames = apiLocalities.map((e) => e['name']?.toString() ?? '').where((n) => n.isNotEmpty).toList();
        // Merge without duplicates
        for (final name in apiNames) {
          if (!loadedList.contains(name)) {
            loadedList.add(name);
          }
        }
        loadedList.sort((a, b) => a.compareTo(b));

        // If preselect is matched, grab census demographics
        if (preselect != null) {
          final matched = apiLocalities.firstWhere(
            (e) => e['name'] == preselect,
            orElse: () => <String, dynamic>{},
          );
          if (matched.isNotEmpty) {
            _selectedLocalityDemographics = matched;
          }
        }
      }
    } catch (e) {
      debugPrint("Error loading localities: $e");
    }

    if (mounted) {
      setState(() {
        _availableLocalities = loadedList;
        _isLoadingLocalities = false;
        if (preselect != null && _availableLocalities.contains(preselect)) {
          _formData['locality'] = preselect;
        }
      });
    }
  }

  Future<void> _pickDate(bool isCompany) async {
    final now = DateTime.now();
    final firstDate = isCompany ? DateTime(1850) : DateTime(1910);
    final initialDate = isCompany ? DateTime(2010) : DateTime(1995);

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: now,
      helpText: isCompany ? "SELECCIONAR FECHA DE FUNDACIÃ“N" : "SELECCIONAR FECHA DE NACIMIENTO",
      cancelText: "CANCELAR",
      confirmText: "ACEPTAR",
    );

    if (picked != null) {
      final formatted = "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      setState(() {
        _dateController.text = formatted;
        if (isCompany) {
          _formData['foundationDate'] = formatted;
        } else {
          _formData['birthDate'] = formatted;
        }
      });
    }
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Por favor revise los campos con error antes de guardar."),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    _formKey.currentState!.save();
    setState(() => _isLoading = true);

    final api = Provider.of<ApiService>(context, listen: false);
    final user = Provider.of<AuthService>(context, listen: false).currentUser;

    if (user != null) {
      bool success = await api.updateProfile(user.id, _formData);
      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("âœ“ Perfil actualizado exitosamente"),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Error al actualizar el perfil en el servidor"),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final role = _formData['role'] ?? 'CITIZEN';
    final isCompany = role == 'COMPANY';

    return Scaffold(
      appBar: AppBar(
        title: Text(isCompany ? "Datos de la Empresa" : "Datos del Ciudadano"),
        actions: [
          IconButton(
            tooltip: "Guardar cambios",
            icon: const Icon(Icons.check, size: 28),
            onPressed: _isLoading ? null : _save,
          )
        ],
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text("Guardando informaciÃ³n en CivicWorks Argentina..."),
                ],
              ),
            )
          : Form(
              key: _formKey,
              child: Scrollbar(
                thumbVisibility: true,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                  children: [
                    _buildRoleBanner(isCompany),
                    const SizedBox(height: 20),

                    // SECTION 1: IdentificaciÃ³n y Documentos Oficiales
                    _buildSectionTitle(
                      title: "1. IdentificaciÃ³n y Documentos",
                      subtitle: "Datos formales requeridos en la RepÃºblica Argentina",
                      icon: Icons.badge_outlined,
                    ),
                    const SizedBox(height: 12),
                    _buildTextField(
                      label: isCompany ? "RazÃ³n Social o Nombre de FantasÃ­a *" : "Nombre y Apellido Completo *",
                      keyName: "fullName",
                      hint: isCompany ? "Ej: Constructora del Litoral S.A." : "Ej: MartÃ­n RodrÃ­guez",
                      icon: Icons.person_outline,
                      isRequired: true,
                    ),

                    if (!isCompany) ...[
                      _buildTextField(
                        label: "DNI (Documento Nacional de Identidad) *",
                        keyName: "dni",
                        hint: "Ej: 34567890 (sin puntos)",
                        icon: Icons.credit_card,
                        isNumber: true,
                        isRequired: true,
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return "El DNI es obligatorio para ciudadanos";
                          }
                          if (!ArgentinaUtils.isValidDni(val)) {
                            return "Ingrese un DNI vÃ¡lido de 7 u 8 dÃ­gitos";
                          }
                          return null;
                        },
                      ),
                      _buildDateField(
                        label: "Fecha de Nacimiento",
                        hint: "AAAA-MM-DD",
                        icon: Icons.cake_outlined,
                        isCompany: false,
                      ),
                    ],

                    if (isCompany) ...[
                      _buildTextField(
                        label: "CUIT de la Empresa (AFIP / ARCA) *",
                        keyName: "cuit",
                        hint: "Ej: 30-71234567-8",
                        icon: Icons.receipt_long_outlined,
                        isRequired: true,
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return "El CUIT es obligatorio para empresas";
                          }
                          if (!ArgentinaUtils.isValidCuit(val)) {
                            return "CUIT invÃ¡lido. Verifique el formato y dÃ­gito verificador.";
                          }
                          return null;
                        },
                      ),
                      _buildDateField(
                        label: "Fecha de ConstituciÃ³n / FundaciÃ³n",
                        hint: "AAAA-MM-DD",
                        icon: Icons.business_outlined,
                        isCompany: true,
                      ),
                    ],

                    const Divider(height: 40),

                    // SECTION 2: Residencia y UbicaciÃ³n en Argentina (INDEC 2022)
                    _buildSectionTitle(
                      title: "2. UbicaciÃ³n en Argentina (Censo INDEC)",
                      subtitle: "Define la jurisdicciÃ³n para el cÃ¡lculo de umbrales ciudadanos",
                      icon: Icons.map_outlined,
                    ),
                    const SizedBox(height: 12),
                    _buildProvinceDropdown(),
                    const SizedBox(height: 12),
                    _buildLocalityDropdown(),
                    if (_selectedLocalityDemographics != null) ...[
                      const SizedBox(height: 8),
                      _buildDemographicsInfoCard(),
                    ],
                    const SizedBox(height: 12),
                    _buildTextField(
                      label: "Domicilio (Calle y Altura) *",
                      keyName: "address",
                      hint: "Ej: Av. Pellegrini 1520",
                      icon: Icons.home_outlined,
                      isRequired: true,
                    ),
                    Row(
                      children: [
                        Expanded(
                          flex: 1,
                          child: _buildTextField(
                            label: "Piso / Depto",
                            keyName: "floor",
                            hint: "Ej: 4Â° B",
                            icon: Icons.stairs_outlined,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 1,
                          child: _buildTextField(
                            label: "CÃ³digo Postal",
                            keyName: "postalCode",
                            hint: "Ej: S2000 / 1414",
                            icon: Icons.local_post_office_outlined,
                          ),
                        ),
                      ],
                    ),

                    const Divider(height: 40),

                    // SECTION 3: Perfil Profesional / Empresarial
                    _buildSectionTitle(
                      title: isCompany ? "3. Actividad Empresarial y Fiscal" : "3. Perfil Ciudadano y OcupaciÃ³n",
                      subtitle: isCompany
                          ? "CondiciÃ³n tributaria y especializaciÃ³n en obras"
                          : "OcupaciÃ³n y aportes a la comunidad",
                      icon: isCompany ? Icons.domain : Icons.engineering_outlined,
                    ),
                    const SizedBox(height: 12),

                    if (!isCompany) ...[
                      _buildTextField(
                        label: "ProfesiÃ³n u Oficio",
                        keyName: "profession",
                        hint: "Ej: Ingeniero Civil, Maestro Mayor de Obra, Docente",
                        icon: Icons.work_outline,
                      ),
                    ],

                    if (isCompany) ...[
                      _buildDropdownField(
                        label: "CondiciÃ³n Fiscal ante AFIP/ARCA",
                        keyName: "taxCategory",
                        icon: Icons.account_balance_outlined,
                        items: ArgentinaUtils.taxCategories,
                      ),
                      const SizedBox(height: 12),
                      _buildDropdownField(
                        label: "Rubro Principal de la Empresa",
                        keyName: "industry",
                        icon: Icons.construction_outlined,
                        items: ArgentinaUtils.companyIndustries,
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        label: "Cantidad Estimada de Empleados",
                        keyName: "employeeCount",
                        hint: "Ej: 25",
                        icon: Icons.groups_outlined,
                        isNumber: true,
                      ),
                    ],

                    const SizedBox(height: 12),
                    _buildTextField(
                      label: "TelÃ©fono de Contacto (Argentina)",
                      keyName: "phoneNumber",
                      hint: "Ej: +54 9 341 512-3456",
                      icon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                    ),
                    _buildTextField(
                      label: "Sitio Web o Red Social",
                      keyName: "websiteOrSocialLink",
                      hint: "Ej: https://miempresa.com.ar",
                      icon: Icons.language_outlined,
                      keyboardType: TextInputType.url,
                    ),
                    _buildTextField(
                      label: "BiografÃ­a / PresentaciÃ³n Institucional",
                      keyName: "bio",
                      hint: isCompany
                          ? "DescripciÃ³n de la constructora, experiencia y certificaciones..."
                          : "Contale a tus vecinos sobre tu perfil y quÃ© obras te interesan...",
                      icon: Icons.notes_outlined,
                      lines: 3,
                    ),

                    const Divider(height: 40),

                    // SECTION 4: Seguridad y RecuperaciÃ³n
                    _buildSectionTitle(
                      title: "4. Seguridad y RecuperaciÃ³n de Cuenta",
                      subtitle: "Para restablecer tu acceso ante olvido de contraseÃ±a",
                      icon: Icons.security_outlined,
                    ),
                    const SizedBox(height: 12),
                    _buildDropdownField(
                      label: "Pregunta de Seguridad",
                      keyName: "securityQuestion",
                      icon: Icons.help_outline,
                      items: ArgentinaUtils.securityQuestions,
                    ),
                    const SizedBox(height: 12),
                    _buildTextField(
                      label: "Respuesta de Seguridad",
                      keyName: "securityAnswer",
                      hint: "EscribÃ­ tu respuesta recordatoria",
                      icon: Icons.lock_outline,
                    ),

                    const SizedBox(height: 30),
                    Semantics(
                      button: true,
                      label: "Guardar todos los cambios del perfil",
                      child: SizedBox(
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: _isLoading ? null : _save,
                          icon: const Icon(Icons.check_circle_outline, size: 22),
                          label: const Text(
                            "GUARDAR DATOS EN CIVICWORKS",
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.indigo.shade800,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildRoleBanner(bool isCompany) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isCompany ? Colors.amber.shade50 : Colors.indigo.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isCompany ? Colors.amber.shade400 : Colors.indigo.shade200),
      ),
      child: Row(
        children: [
          Icon(
            isCompany ? Icons.business : Icons.person_pin,
            size: 32,
            color: isCompany ? Colors.orange.shade800 : Colors.indigo.shade800,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isCompany ? "Perfil de Empresa Constructora / Contratista" : "Perfil de Ciudadano Argentino",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isCompany ? Colors.orange.shade900 : Colors.indigo.shade900,
                  ),
                ),
                Text(
                  isCompany
                      ? "Habilitada para postular presupuestos y ejecutar obras pÃºblicas auditadas."
                      : "Facultado para proponer proyectos comunitarios, votar y auditar hitos vecinales.",
                  style: const TextStyle(fontSize: 12, color: Colors.black87),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSectionTitle({required String title, required String subtitle, required IconData icon}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.indigo.shade700, size: 24),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required String label,
    required String keyName,
    String? hint,
    IconData? icon,
    int lines = 1,
    bool isNumber = false,
    bool isRequired = false,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Semantics(
        label: label,
        hint: hint,
        child: TextFormField(
          initialValue: _formData[keyName]?.toString() ?? '',
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            prefixIcon: icon != null ? Icon(icon, color: Colors.indigo.shade600) : null,
            border: const OutlineInputBorder(),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          ),
          maxLines: lines,
          keyboardType: keyboardType ?? (isNumber ? TextInputType.number : (lines > 1 ? TextInputType.multiline : TextInputType.text)),
          textInputAction: lines > 1 ? TextInputAction.newline : TextInputAction.next,
          validator: validator ??
              (isRequired
                  ? (v) => (v == null || v.trim().isEmpty) ? "Este campo es requerido" : null
                  : null),
          onChanged: (val) {
            if (isNumber) {
              _formData[keyName] = int.tryParse(val.trim());
            } else {
              _formData[keyName] = val.trim();
            }
          },
        ),
      ),
    );
  }

  Widget _buildDateField({
    required String label,
    required String hint,
    required IconData icon,
    required bool isCompany,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Semantics(
        label: label,
        button: true,
        child: TextFormField(
          controller: _dateController,
          readOnly: true,
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            prefixIcon: Icon(icon, color: Colors.indigo.shade600),
            suffixIcon: IconButton(
              icon: const Icon(Icons.calendar_month, color: Colors.indigo),
              onPressed: () => _pickDate(isCompany),
            ),
            border: const OutlineInputBorder(),
          ),
          onTap: () => _pickDate(isCompany),
        ),
      ),
    );
  }

  Widget _buildProvinceDropdown() {
    final currentProv = _formData['province']?.toString();
    final provincesList = LocationData.argentinaProvinces;

    return Semantics(
      label: "Seleccionar provincia argentina",
      child: DropdownButtonFormField<String>(
        isExpanded: true,
        initialValue: provincesList.contains(currentProv) ? currentProv : null,
        decoration: InputDecoration(
          labelText: "Provincia de Residencia / Sede *",
          prefixIcon: Icon(Icons.location_on_outlined, color: Colors.indigo.shade600),
          border: const OutlineInputBorder(),
        ),
        hint: const Text("SeleccionÃ¡ tu provincia"),
        items: provincesList.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
        validator: (v) => (v == null || v.isEmpty) ? "Debe seleccionar una provincia" : null,
        onChanged: (val) {
          if (val != null) {
            setState(() {
              _formData['province'] = val;
              _formData['locality'] = null;
              _selectedLocalityDemographics = null;
            });
            _loadLocalitiesForProvince(val);
          }
        },
      ),
    );
  }

  Widget _buildLocalityDropdown() {
    final currentLoc = _formData['locality']?.toString();
    final bool hasProvince = _formData['province'] != null && _formData['province'].toString().isNotEmpty;

    return Semantics(
      label: "Seleccionar localidad o municipio del Censo 2022",
      child: Stack(
        alignment: Alignment.centerRight,
        children: [
          DropdownButtonFormField<String>(
        isExpanded: true,
            initialValue: _availableLocalities.contains(currentLoc) ? currentLoc : null,
            decoration: InputDecoration(
              labelText: "Municipio / Localidad (Censo INDEC 2022) *",
              prefixIcon: Icon(Icons.location_city, color: Colors.indigo.shade600),
              border: const OutlineInputBorder(),
              helperText: hasProvince
                  ? "${_availableLocalities.length} localidades disponibles en ${_formData['province']}"
                  : "Primero elija una provincia",
            ),
            hint: Text(hasProvince ? "SeleccionÃ¡ la localidad" : "ElegÃ­ primero una provincia"),
            items: _availableLocalities.map((loc) => DropdownMenuItem(value: loc, child: Text(loc))).toList(),
            validator: (v) => (v == null || v.isEmpty) ? "Debe seleccionar una localidad" : null,
            onChanged: !hasProvince
                ? null
                : (val) {
                    setState(() {
                      _formData['locality'] = val;
                    });
                  },
          ),
          if (_isLoadingLocalities)
            const Padding(
              padding: EdgeInsets.only(right: 36, bottom: 20),
              child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
            ),
        ],
      ),
    );
  }

  Widget _buildDemographicsInfoCard() {
    final pop = _selectedLocalityDemographics!['population'] ?? 0;
    final viv = _selectedLocalityDemographics!['housingUnits'] ?? 0;
    final codgl = _selectedLocalityDemographics!['codgl'] ?? '';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green.shade300),
      ),
      child: Row(
        children: [
          Icon(Icons.analytics_outlined, color: Colors.green.shade800, size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              "Datos Censo 2022 (INDEC $codgl): $pop habitantes | $viv viviendas registradas",
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.green.shade900),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String keyName,
    required IconData icon,
    required List<String> items,
  }) {
    final currentVal = _formData[keyName]?.toString();
    final bool match = items.contains(currentVal);

    return Semantics(
      label: label,
      child: DropdownButtonFormField<String>(
        isExpanded: true,
        initialValue: match ? currentVal : null,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.indigo.shade600),
          border: const OutlineInputBorder(),
        ),
        hint: Text("Seleccionar $label"),
        items: items.map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
        onChanged: (val) {
          setState(() {
            _formData[keyName] = val;
          });
        },
      ),
    );
  }
}
