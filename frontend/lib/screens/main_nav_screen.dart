import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import 'map_home_screen.dart';
import 'feed_screen.dart';
import 'profile_screen.dart';
import 'chat_feed_screen.dart';

class MainNavScreen extends StatefulWidget {
  const MainNavScreen({super.key});
  
  @override
  State<MainNavScreen> createState() => _MainNavScreenState();
}

class _MainNavScreenState extends State<MainNavScreen> {
  int _idx = 0;

  final List<Widget> _pages = const [
    MapHomeScreen(),
    FeedScreen(),
    ChatFeedScreen(),
    ProfileScreen(),
  ];

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Cerrar Sesión"),
        content: const Text("¿Estás seguro que querés cerrar la sesión en CivicWorks?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancelar"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              Provider.of<AuthService>(context, listen: false).logout();
            },
            child: const Text("Cerrar Sesión", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    final user = auth.currentUser;
    final roleLabel = (user?.isCompany ?? false) ? '🏢 Empresa' : '👷 Ciudadano';

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.location_city, size: 22),
            SizedBox(width: 8),
            Text('Civic Works Argentina'),
          ],
        ),
        actions: [
          if (user != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Center(
                child: Chip(
                  label: Text(roleLabel, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  backgroundColor: user.isCompany
                      ? Colors.orange.shade100
                      : Colors.green.shade100,
                ),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Cerrar Sesión",
            onPressed: () => _confirmLogout(context),
          ),
        ],
      ),
      body: IndexedStack(index: _idx, children: _pages),
      floatingActionButton: _idx != 2
          ? FloatingActionButton.extended(
              heroTag: 'chat_fab',
              onPressed: () {
                setState(() => _idx = 2);
              },
              backgroundColor: Theme.of(context).colorScheme.primary,
              icon: const Icon(Icons.chat_bubble_outline, color: Colors.white),
              label: const Text("Debate Ciudadano", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _idx,
        onDestinationSelected: (i) => setState(() => _idx = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: 'Mapa',
          ),
          NavigationDestination(
            icon: Icon(Icons.format_list_bulleted_outlined),
            selectedIcon: Icon(Icons.format_list_bulleted),
            label: 'Obras',
          ),
          NavigationDestination(
            icon: Icon(Icons.forum_outlined),
            selectedIcon: Icon(Icons.forum),
            label: 'Debate',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
