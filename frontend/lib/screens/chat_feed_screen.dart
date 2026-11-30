import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../models/project_model.dart';
import '../widgets/breadcrumbs_widget.dart';
import 'project_discussion_screen.dart';

class ChatFeedScreen extends StatefulWidget {
  const ChatFeedScreen({super.key});

  @override
  State<ChatFeedScreen> createState() => _ChatFeedScreenState();
}

class _ChatFeedScreenState extends State<ChatFeedScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final TextEditingController _searchCtrl = TextEditingController();
  String _filter = '';

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _searchCtrl.addListener(() {
      setState(() {
        _filter = _searchCtrl.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final api = Provider.of<ApiService>(context);
    final user = Provider.of<AuthService>(context).currentUser;
    final allProjects = api.projects;

    // Filter projects by search
    final filtered = _filter.isEmpty
        ? allProjects
        : allProjects.where((p) {
            final titleMatch = p.title.toLowerCase().contains(_filter);
            final zoneMatch = p.zone.toLowerCase().contains(_filter);
            return titleMatch || zoneMatch;
          }).toList();

    // Split projects by local (matching user zone) vs global/public
    final userLoc = user?.locality.trim().toLowerCase() ?? '';
    final localProjects = userLoc.isNotEmpty
        ? filtered.where((p) {
            final projectZone = p.zone.toLowerCase();
            return projectZone.contains(userLoc) || userLoc.contains(projectZone);
          }).toList()
        : filtered;

    final publicProjects = filtered;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Debate Ciudadano'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(88),
          child: Column(
            children: [
              const BreadcrumbsWidget(
                currentPath: '/chat',
                items: [
                  BreadcrumbItem(title: 'Inicio', path: '/'),
                  BreadcrumbItem(title: 'Debate'),
                ],
              ),
              TabBar(
                controller: _tabCtrl,
                indicatorColor: Colors.white,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                tabs: [
                  Tab(
                    icon: const Icon(Icons.location_on, size: 18),
                    text: userLoc.isNotEmpty ? 'Vecinal ($userLoc)' : 'Vecinal',
                  ),
                  const Tab(
                    icon: Icon(Icons.public, size: 18),
                    text: 'Todas las Obras',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Buscar debate por obra o localidad...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _filter.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => _searchCtrl.clear(),
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
              ),
            ),
          ),
          Expanded(
            child: api.isLoading
                ? const Center(child: CircularProgressIndicator())
                : TabBarView(
                    controller: _tabCtrl,
                    children: [
                      _buildProjectList(context, localProjects, isLocal: true),
                      _buildProjectList(context, publicProjects, isLocal: false),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectList(BuildContext context, List<Project> list, {required bool isLocal}) {
    if (list.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.forum_outlined, size: 64, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              Text(
                isLocal
                    ? 'No hay debates abiertos en tu localidad.'
                    : 'No se encontraron obras para debatir.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey.shade600, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                isLocal
                    ? 'Explorá la pestaña "Todas las Obras" para participar en debates públicos.'
                    : 'Probá con otro término de búsqueda.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => Provider.of<ApiService>(context, listen: false).fetchProjects(),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        itemCount: list.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, i) {
          final p = list[i];
          return Card(
            elevation: 1.5,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: CircleAvatar(
                backgroundColor: Colors.indigo.shade50,
                child: Icon(Icons.forum, color: Colors.indigo.shade700),
              ),
              title: Text(
                p.title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Row(
                  children: [
                    Icon(Icons.place, size: 14, color: Colors.grey.shade600),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        p.zone,
                        style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.indigo.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        p.status,
                        style: TextStyle(
                          color: Colors.indigo.shade800,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              trailing: const Icon(Icons.chevron_right, color: Colors.grey),
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProjectDiscussionScreen(project: p),
                  ),
                );
                if (context.mounted) {
                  Provider.of<ApiService>(context, listen: false).fetchProjects();
                }
              },
            ),
          );
        },
      ),
    );
  }
}
