import 'package:flutter/material.dart';
import '../models/milestone_model.dart';

class MilestoneCard extends StatelessWidget {
  final Milestone milestone;
  final bool isCompany;
  final VoidCallback? onValidate;
  final VoidCallback? onComplete;

  const MilestoneCard({
    super.key,
    required this.milestone,
    required this.isCompany,
    this.onValidate,
    this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    final isCompleted = milestone.status == 'COMPLETED' || milestone.status == 'VALIDATED';
    final isCurrent = milestone.status == 'IN_PROGRESS' || milestone.status == 'VALIDATING';

    Color color = Colors.grey.shade200;
    if (isCompleted) color = Colors.green;
    if (isCurrent) color = Colors.orange;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    milestone.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Chip(
                  label: Text(
                    milestone.status,
                    style: TextStyle(
                      fontSize: 10,
                      color: isCompleted || isCurrent ? Colors.white : Colors.black87,
                    ),
                  ),
                  backgroundColor: color,
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
            if (milestone.description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(milestone.description),
            ],
            if (milestone.amount != null && milestone.amount! > 0) ...[
              const SizedBox(height: 8),
              Text(
                'Presupuesto: \$${milestone.amount!.toStringAsFixed(0)}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
            if (milestone.positiveVotes > 0 || milestone.negativeVotes > 0) ...[
              const SizedBox(height: 8),
              Text(
                'Votos: ${milestone.positiveVotes} SI / ${milestone.negativeVotes} NO',
                style: const TextStyle(fontSize: 12),
              ),
            ],
            if (isCurrent && isCompany && onComplete != null) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.upload_file),
                  label: const Text('SUBIR EVIDENCIA & FINALIZAR HITO'),
                  onPressed: onComplete,
                ),
              ),
            ],
            if (isCurrent && !isCompany && onValidate != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.thumb_up),
                      label: const Text('CONFORME'),
                      onPressed: onValidate,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.thumb_down),
                      label: const Text('DUDAS'),
                      onPressed: onValidate,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}