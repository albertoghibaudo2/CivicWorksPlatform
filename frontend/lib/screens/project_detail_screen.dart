import 'package:flutter/material.dart';
import '../models/project_model.dart';

class ProjectDetailScreen extends StatefulWidget {
  final Project? project;
  final String? title;
  final String description;
  
  const ProjectDetailScreen({
    super.key,
    this.project,
    this.title,
    this.description = '',
  });

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final title = widget.project?.title ?? widget.title ?? 'Detalle de la Obra';
    final desc = widget.project?.description ?? widget.description;
    final project = widget.project;

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (project != null) ...[
              Row(
                children: [
                  Chip(label: Text(project.zone), backgroundColor: Colors.indigo.shade50),
                  const SizedBox(width: 8),
                  Chip(label: Text(project.status.replaceAll('_', ' ')), backgroundColor: Colors.green.shade50),
                ],
              ),
              const SizedBox(height: 12),
            ],
            if (desc.isNotEmpty) ...[
              Text(
                desc,
                style: const TextStyle(fontSize: 16, height: 1.4),
              ),
              const SizedBox(height: 20),
            ],
            if (project != null) ...[
              Text(
                "Presupuesto Requerido: \$${project.budgetRequired.toStringAsFixed(0)}",
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              Text(
                "Fondos Recaudados: \$${project.budgetCollected.toStringAsFixed(0)}",
                style: TextStyle(color: Colors.green.shade800, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 20),
            ],
            ElevatedButton.icon(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
              label: const Text('Volver'),
            ),
          ],
        ),
      ),
    );
  }
}
