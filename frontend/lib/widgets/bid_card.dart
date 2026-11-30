import 'package:flutter/material.dart';
import '../models/budget_proposal.dart';

class BidCard extends StatelessWidget {
  final BudgetProposal proposal;
  final bool isOwner;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onVote;

  const BidCard({
    super.key,
    required this.proposal,
    required this.isOwner,
    this.onEdit,
    this.onDelete,
    this.onVote,
  });

  @override
  Widget build(BuildContext context) {
    double pct = proposal.percentage;
    if (pct > 1.0) pct = 1.0;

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
                Text(
                  'Propuesta: \$${proposal.amount.toStringAsFixed(0)}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text(
                  'Votos: ${proposal.votes}/${proposal.totalCitizens}',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: pct,
              backgroundColor: Colors.grey.shade300,
              color: pct >= 0.8 ? Colors.green : Colors.blue,
            ),
            if (proposal.description != null && proposal.description!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(proposal.description ?? ''),
            ],
            if (proposal.milestones.isNotEmpty) ...[
              const SizedBox(height: 8),
              const Text(
                'Desglose de Fases:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const SizedBox(height: 4),
              ...proposal.milestones.map((m) => Padding(
                padding: const EdgeInsets.only(left: 8, top: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '• ${m.name}: \$${m.amount.toStringAsFixed(0)}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        ),
                        Text(
                          '${m.durationDays} días',
                          style: const TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ),
                    if (m.description.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: Text(
                          m.description,
                          style: const TextStyle(fontSize: 11, color: Colors.black54),
                        ),
                      ),
                  ],
                ),
              )),
            ],
            const SizedBox(height: 8),
            if (isOwner) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (onEdit != null)
                    TextButton.icon(
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit, size: 16),
                      label: const Text('EDITAR', style: TextStyle(fontSize: 12)),
                    ),
                  if (onDelete != null)
                    TextButton.icon(
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete, size: 16, color: Colors.red),
                      label: const Text(
                        'ELIMINAR',
                        style: TextStyle(fontSize: 12, color: Colors.red),
                      ),
                    ),
                ],
              ),
            ] else if (onVote != null) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onVote,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('VOTAR ESTA PROPUESTA'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}