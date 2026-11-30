import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../utils/location_data.dart';

class CreateProjectScreen extends StatefulWidget {
  final LatLng? initialLocation;
  const CreateProjectScreen({super.key, this.initialLocation});
  @override
  State<CreateProjectScreen> createState() => _CreateProjectScreenState();
}

class _CreateProjectScreenState extends State<CreateProjectScreen> {
  int _currentStep = 0;
  final _formKey1 = GlobalKey<FormState>(); // Step 1: Vision
  final _formKey3 = GlobalKey<FormState>(); // Step 3: Details

  // Data
  String title = '';
  String scope = 'LOCAL';
  String selectedCountry = "Argentina";
  String? selectedProv;
  String? selectedLoc;
  List<String> _provinces = LocationData.argentinaProvinces;
  List<Map<String, dynamic>> _localities = [];
  bool _isLoadingProvinces = false;
  bool _isLoadingLocalities = false;

  late LatLng _selectedLocation;
  String desc = '';
  
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _selectedLocation = widget.initialLocation ?? LatLng(-32.9468, -60.6393);
    _loadProvinces();
  }

  Future<void> _loadProvinces() async {
    setState(() => _isLoadingProvinces = true);
    try {
      final api = Provider.of<ApiService>(context, listen: false);
      final provs = await api.getProvinces();
      if (provs.isNotEmpty && mounted) {
        setState(() {
          _provinces = provs;
        });
      }
    } catch (e) {
      debugPrint("Error loading provinces: $e");
    } finally {
      if (mounted) setState(() => _isLoadingProvinces = false);
    }
  }

  Future<void> _onProvinceChanged(String? val) async {
    setState(() {
      selectedProv = val;
      selectedLoc = null;
      _localities = (val != null && LocationData.localities.containsKey(val))
          ? LocationData.localities[val]!.map((name) => {'cityName': name, 'population': 0}).toList()
          : [];
      _isLoadingLocalities = true;
    });
    if (val != null) {
      try {
        final api = Provider.of<ApiService>(context, listen: false);
        final locs = await api.getLocalities(val);
        if (locs.isNotEmpty && mounted) {
          setState(() {
            _localities = locs;
          });
        }
      } catch (e) {
        debugPrint("Error loading localities: $e");
      } finally {
        if (mounted) setState(() => _isLoadingLocalities = false);
      }
    } else {
      setState(() => _isLoadingLocalities = false);
    }
  }

  void _onLocalityChanged(String? val) {
    setState(() => selectedLoc = val);
    // Simple coordinate mapping based on name if available in legacy LocationData
    if (val != null && LocationData.coordinates.containsKey(val)) {
      final coords = LocationData.coordinates[val]!;
      final newPos = LatLng(coords['lat']!, coords['lng']!);
      setState(() => _selectedLocation = newPos);
      _mapController.move(newPos, 13.0);
    }
  }

  void _submit() {
    if (_formKey3.currentState!.validate()) {
      _formKey3.currentState!.save();
      final data = {
        'title': title, 'description': desc,
        'latitude': _selectedLocation.latitude, 'longitude': _selectedLocation.longitude,
        'scope': scope,
        'country': selectedCountry,
        'zone': selectedLoc,
        'tags': tags
      };
      final api = Provider.of<ApiService>(context, listen: false);
      api.proposeProject(data).then((_) {
        api.fetchProjects(); // Refresh the global list
        if (mounted) Navigator.pop(context);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Nueva Propuesta")),
      body: Stepper(
        type: StepperType.horizontal,
        currentStep: _currentStep,
        onStepContinue: () {
          if (_currentStep == 0) {
              if (_formKey1.currentState!.validate()) {
                  _formKey1.currentState!.save();
                  setState(() => _currentStep++);
              }
          } else if (_currentStep == 1) {
              if (selectedLoc != null) setState(() => _currentStep++);
              else ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Seleccione una localidad")));
          } else {
              _submit();
          }
        },
        onStepCancel: () {
          if (_currentStep > 0) setState(() => _currentStep--);
          else Navigator.pop(context);
        },
        controlsBuilder: (ctx, details) {
           return Padding(
             padding: const EdgeInsets.only(top: 20),
             child: Row(
               children: [
                 FilledButton(onPressed: details.onStepContinue, child: Text(_currentStep == 2 ? "PUBLICAR" : "SIGUIENTE")),
                 const SizedBox(width: 10),
                 TextButton(onPressed: details.onStepCancel, child: Text(_currentStep == 0 ? "CANCELAR" : "ATRÁS")),
               ],
             ),
           );
        },
        steps: [
          Step(
            title: const Text("Visión"),
            isActive: _currentStep >= 0,
            content: Form(
              key: _formKey1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    decoration: const InputDecoration(labelText: "Título del Proyecto", border: OutlineInputBorder()),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'El título es obligatorio';
                      if (v.length > 100) return 'Máximo 100 caracteres';
                      return null;
                    },
                    onSaved: (v) => title = v!,
                  ),
                  const SizedBox(height: 15),
                  const Text("Alcance", style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  Wrap(
                    spacing: 8,
                    children: [
                      _buildChoiceChip('LOCAL', 'Municipal'),
                      _buildChoiceChip('PROVINCIAL', 'Provincial'),
                      _buildChoiceChip('NATIONAL', 'Nacional'),
                    ],
                  )
                ],
              ),
            ),
          ),
          Step(
            title: const Text("Ubicación"),
            isActive: _currentStep >= 1,
            content: Column(
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selectedCountry,
                  decoration: const InputDecoration(labelText: "País"),
                  items: LocationData.countries.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setState(() { selectedCountry = v!; selectedProv = null; selectedLoc = null; _provinces = LocationData.provinces[selectedCountry] ?? []; _localities = []; }),
                ),
                DropdownButtonFormField<String>(
                  initialValue: selectedProv,
                  decoration: InputDecoration(
                    labelText: "Provincia",
                    suffixIcon: _isLoadingProvinces ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : null,
                  ),
                  items: _provinces.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                  onChanged: _onProvinceChanged,
                ),
                DropdownButtonFormField<String>(
                  initialValue: selectedLoc,
                  decoration: InputDecoration(
                    labelText: "Localidad",
                    suffixIcon: _isLoadingLocalities ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : null,
                  ),
                  items: _localities.map((l) => DropdownMenuItem<String>(
                    value: l['cityName'], 
                    child: Text("${l['cityName']} (${l['population']} hab.)")
                  )).toList(),
                  onChanged: _onLocalityChanged,
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 200,
                  child: FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(center: _selectedLocation, zoom: 13, onTap: (_, p) => setState(() => _selectedLocation = p)),
                    children: [
                      TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png'),
                      MarkerLayer(markers: [Marker(point: _selectedLocation, width:40, height:40, builder:(_) => const Icon(Icons.location_on, color: Colors.indigo, size: 40))])
                    ],
                  ),
                ),
                const Text("Toca en el mapa para ajustar la ubicación precisa", style: TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
          Step(
            title: const Text("Detalles"),
            isActive: _currentStep >= 2,
            content: Form(
              key: _formKey3,
              child: Column(
                children: [
                  TextFormField(
                    decoration: const InputDecoration(labelText: "Descripción Detallada", border: OutlineInputBorder(), alignLabelWithHint: true),
                    maxLines: 6,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'La descripción es obligatoria';
                      if (v.length > 2000) return 'Máximo 2000 caracteres';
                      return null;
                    },
                    onSaved: (v) => desc = v!,
                  ),
                  const SizedBox(height: 15),
                  // Tags Input
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Etiquetas (tags)", style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 5),
                      Wrap(
                        spacing: 8,
                        children: tags.map((tag) => Chip(
                          label: Text(tag),
                          onDeleted: () => setState(() => tags.remove(tag)),
                        )).toList(),
                      ),
                      TextField(
                        controller: _tagController,
                        decoration: InputDecoration(
                          labelText: "Agregar etiqueta (Enter para agregar)",
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.add),
                            onPressed: _addTag,
                          )
                        ),
                        onSubmitted: (_) => _addTag(),
                      )
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Tags Logic
  List<String> tags = [];
  final _tagController = TextEditingController();

  void _addTag() {
    final t = _tagController.text.trim();
    if(t.isNotEmpty && !tags.contains(t)) {
      setState(() => tags.add(t));
      _tagController.clear();
    }
  }

  Widget _buildChoiceChip(String value, String label) {
    return ChoiceChip(
      label: Text(label),
      selected: scope == value,
      onSelected: (bool selected) {
        if(selected) setState(() => scope = value);
      },
    );
  }
}