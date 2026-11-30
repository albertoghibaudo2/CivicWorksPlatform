import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import '../services/api_service.dart';
import '../models/project_model.dart';
import 'project_discussion_screen.dart';
import 'create_project_screen.dart';

class MapHomeScreen extends StatefulWidget {
  const MapHomeScreen({super.key});

  @override
  State<MapHomeScreen> createState() => _MapHomeScreenState();
}

class _MapHomeScreenState extends State<MapHomeScreen> {
  final MapController _mapController = MapController();
  // Filter state: null means "show all"
  String? _statusFilter;
  bool _locating = false;

  // US-010: marker color by project status
  // 🟡 Propuesta ciudadana (Sin presupuesto) -> yellow
  // 🔵 En fase de financiamiento -> blue
  // 🟠 Obra en ejecución -> orange
  // 🟢 Obra finalizada -> green
  static const Map<String, Color> _statusColors = {
    'PROPOSED': Colors.yellow,
    'FUNDING': Colors.blue,
    'IN_FUNDING': Colors.blue,
    'IN_PROGRESS': Colors.orange,
    'COMPLETED': Colors.green,
  };

  static Color _colorFor(Project p) =>
      _statusColors[p.status] ?? Colors.red;

  static const LatLng _center = LatLng(-32.9468, -60.6393);

  // US-010: geolocalización automática para centrar el mapa en el usuario
  Future<void> _centerOnUser() async {
    setState(() => _locating = true);
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Servicio de ubicación desactivado")));
        }
        return;
      }
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Permiso de ubicación denegado")));
          }
          return;
        }
      }
      final pos = await Geolocator.getCurrentPosition();
      if (mounted) {
        _mapController.move(LatLng(pos.latitude, pos.longitude), 14);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("No se pudo obtener ubicación: $e")));
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  List<Project> _filtered(ApiService api) {
    final list = api.projects;
    if (_statusFilter == null) return list;
    return list.where((p) => p.status == _statusFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    final api = Provider.of<ApiService>(context);
    // Demo center Rosario
    const center = _center;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Obras en tu Localidad"),
        actions: [
          IconButton(
            icon: _locating
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.my_location),
            tooltip: "Centrar en mi ubicación",
            onPressed: _locating ? null : _centerOnUser,
          )
        ],
      ),
      body: Column(
        children: [
          // US-010: status filter chips
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: const Text("Todos"),
                    selected: _statusFilter == null,
                    onSelected: (_) => setState(() => _statusFilter = null),
                  ),
                  const SizedBox(width: 6),
                  ..._statusColors.keys.map((status) => Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: FilterChip(
                          avatar: CircleAvatar(
                            backgroundColor: _statusColors[status],
                            radius: 6,
                          ),
                          label: Text(status),
                          selected: _statusFilter == status,
                          onSelected: (_) => setState(() => _statusFilter = status),
                        ),
                      )),
                ],
              ),
            ),
          ),
          Expanded(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                center: center,
                zoom: 13,
                onTap: (tapPos, point) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => CreateProjectScreen(initialLocation: point)),
                  );
                },
              ),
              children: [
                TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png'),
                MarkerLayer(
                  markers: _filtered(api).map((p) => Marker(
                    point: LatLng(p.latitude, p.longitude),
                    width: 50,
                    height: 50,
                    builder: (ctx) => GestureDetector(
                      onTap: () => _showProjectPreview(context, p),
                      child: Icon(Icons.location_on,
                          color: _colorFor(p), size: 40),
                    ),
                  )).toList(),
                )
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _mapController.move(_center, 13);
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateProjectScreen()),
          );
        },
        backgroundColor: Colors.indigo,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _showProjectPreview(BuildContext context, Project p) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(16),
        height: 250,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(p.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            Chip(label: Text(p.status)),
            const SizedBox(height: 10),
            Text(p.description, maxLines: 2, overflow: TextOverflow.ellipsis),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.chat),
                label: const Text("ENTRAR AL DEBATE & VOTAR"),
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => ProjectDiscussionScreen(project: p)));
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
              ),
            )
          ],
        ),
      ),
    );
  }
}
