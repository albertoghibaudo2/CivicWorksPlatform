import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/social_post.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  final int? targetUserId;
  const ProfileScreen({Key? key, this.targetUserId}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? profileData;
  List<SocialPost> wallPosts = [];
  bool isLoading = true;

  final TextEditingController _wallPostCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => isLoading = true);
    final api = Provider.of<ApiService>(context, listen: false);
    final auth = Provider.of<AuthService>(context, listen: false);
    final target = widget.targetUserId ?? auth.currentUser?.id;
    
    if (target == null) return;
    
    final data = await api.getProfileData(target);
    final posts = await api.getWall(target);
    if(mounted) {
      setState(() {
        profileData = data;
        wallPosts = posts.reversed.toList();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (profileData == null) return const Scaffold(body: Center(child: Text("Error fetching profile")));

    final user = Provider.of<AuthService>(context).currentUser;
    final target = widget.targetUserId ?? user?.id;
    final isMe = user?.id == target;
    final name = profileData!['fullName'] ?? '';
    
    // Extracted arrays
    final List skillsData = profileData!['skills'] ?? [];
    
    return Scaffold(
      appBar: AppBar(
        title: Text(isMe ? "Mi Perfil" : "Perfil de $name"),
        actions: [
          if (isMe) 
            IconButton(
              icon: const Icon(Icons.edit), 
              onPressed: () async {
                 final needsReload = await Navigator.push(context, MaterialPageRoute(builder: (_) => EditProfileScreen(initialData: profileData!)));
                 if (needsReload == true) _load();
              }
            ),
          if (isMe)
            IconButton(
              icon: const Icon(Icons.security),
              onPressed: () => _showChangePasswordDialog(context),
            )
        ]
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(profileData!),
            const Divider(),
            if (skillsData.isNotEmpty) _buildSkills(skillsData),
            const Divider(),
            if (isMe) _buildWallInput(),
            _buildWallFeed(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(Map<String, dynamic> data) {
    final name = data['fullName'] ?? '';
    final role = data['role'] ?? '';
    final bio = data['bio'];
    final phone = data['phoneNumber'];
    final prof = data['profession'];
    final ind = data['industry'];
    final prov = data['province'];
    final loc = data['locality'];
    final addr = data['address'];
    final dni = data['dni'];
    final cuit = data['cuit'];
    final taxCat = data['taxCategory'];
    final employees = data['employeeCount'];
    final isCompany = role == 'COMPANY';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isCompany ? Colors.amber.shade50 : Colors.indigo.shade50,
        border: Border(bottom: BorderSide(color: isCompany ? Colors.amber.shade200 : Colors.indigo.shade100)),
      ),
      child: Column(
        children: [
          CircleAvatar(
             radius: 40,
             backgroundColor: isCompany ? Colors.orange.shade700 : Colors.indigo.shade700,
             child: Text(name.isNotEmpty ? name.substring(0, 1).toUpperCase() : '?', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
          const SizedBox(height: 10),
          Text(name, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Chip(
            avatar: Icon(isCompany ? Icons.business : Icons.person, size: 16, color: isCompany ? Colors.orange.shade900 : Colors.indigo.shade900),
            label: Text(
              isCompany ? "Empresa Contratista (Argentina)" : "Ciudadano Argentino",
              style: TextStyle(fontWeight: FontWeight.w600, color: isCompany ? Colors.orange.shade900 : Colors.indigo.shade900),
            ),
            backgroundColor: isCompany ? Colors.amber.shade100 : Colors.indigo.shade100,
          ),
          const SizedBox(height: 8),

          // Location Badge
          if (prov != null || loc != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.location_on, size: 18, color: Colors.indigo.shade700),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      "${loc ?? ''}${loc != null && prov != null ? ', ' : ''}${prov ?? ''} (Argentina)",
                      style: TextStyle(fontWeight: FontWeight.w600, color: Colors.indigo.shade900),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),

          // Document ID: DNI or CUIT
          if (!isCompany && dni != null && dni.toString().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text("DNI: $dni", style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black87)),
            ),
          if (isCompany && cuit != null && cuit.toString().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text("CUIT (AFIP/ARCA): $cuit", style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black87)),
            ),

          if (isCompany && taxCat != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text("Condición Fiscal: $taxCat", style: TextStyle(color: Colors.grey.shade800)),
            ),

          if (isCompany && employees != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text("Dotación: $employees empleados", style: TextStyle(color: Colors.grey.shade800)),
            ),

          if (prof != null) Text(prof, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo)),
          if (ind != null) Text("Rubro: $ind", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo)),
          if (addr != null && addr.toString().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text("Domicilio: $addr", style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
            ),
          if (bio != null && bio.toString().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                bio,
                textAlign: TextAlign.center,
                style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.black87),
              ),
            ),
          if (phone != null && phone.toString().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text("📞 $phone", style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w500)),
            ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    final oldPass = TextEditingController();
    final newPass = TextEditingController();
    
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text("Cambiar Contraseña"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(controller: oldPass, obscureText: true, decoration: const InputDecoration(labelText: "Contraseña Actual")),
          TextField(controller: newPass, obscureText: true, decoration: const InputDecoration(labelText: "Nueva Contraseña")),
        ],
      ),
      actions: [
        TextButton(child: const Text("Cancelar"), onPressed: () => Navigator.pop(ctx)),
        ElevatedButton(child: const Text("Guardar"), onPressed: () async {
          final api = Provider.of<ApiService>(context, listen: false);
          final user = Provider.of<AuthService>(context, listen: false).currentUser;
          if(user != null && oldPass.text.isNotEmpty && newPass.text.isNotEmpty) {
             final msg = await api.changePassword(user.id, oldPass.text, newPass.text);
             Navigator.pop(ctx);
             ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
          }
        })
      ],
    ));
  }

  Widget _buildSkills(List skills) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Habilidades y Certificaciones", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: skills.map((s) => Chip(
              label: Text(s['name']),
              backgroundColor: Colors.green.shade100,
            )).toList(),
          )
        ],
      ),
    );
  }

  Widget _buildWallInput() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _wallPostCtrl,
              decoration: const InputDecoration(
                hintText: "Publica un estado o trabajo realizado...",
                border: OutlineInputBorder(),
                isDense: true
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send, color: Colors.blue),
            onPressed: () async {
              if (_wallPostCtrl.text.isNotEmpty) {
                 final user = Provider.of<AuthService>(context, listen: false).currentUser;
                 final target = widget.targetUserId ?? user?.id;
                 if(target != null) {
                    await Provider.of<ApiService>(context, listen: false).sendWallPost(target, _wallPostCtrl.text);
                 }
                 _wallPostCtrl.clear();
                 _load();
              }
            },
          )
        ],
      ),
    );
  }

  Widget _buildWallFeed() {
    if (wallPosts.isEmpty) {
       return const Padding(
         padding: EdgeInsets.all(32.0),
         child: Center(child: Text("El muro está vacío.")),
       );
    }
    
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: wallPosts.length,
      itemBuilder: (ctx, i) {
        final currentPost = wallPosts[i];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.person, color: Colors.grey),
                    const SizedBox(width: 8),
                    Text(currentPost.authorName, style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(currentPost.content, style: const TextStyle(fontSize: 16)),
              ],
            ),
          ),
        );
      }
    );
  }
}
