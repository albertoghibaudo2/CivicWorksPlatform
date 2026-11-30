import 'proposal_milestone.dart';

class BudgetProposal {
  final int? id;
  final int projectId;
  final int? companyId;
  final String? companyName;
  final String? description;
  final String? attachmentUrl;
  final double amount;
  final int votes;
  final int totalCitizens;
  final List<ProposalMilestone> milestones;

  BudgetProposal({
    this.id, required this.projectId, this.companyId, this.companyName,
    this.description, this.attachmentUrl,
    required this.amount, required this.votes, required this.totalCitizens,
    this.milestones = const []
  });

  factory BudgetProposal.fromJson(Map<String, dynamic> json) {
    return BudgetProposal(
      id: json['id'],
      projectId: json['projectId'],
      companyId: json['companyId'],
      companyName: json['companyName'] ?? 'Empresa',
      description: json['description'],
      attachmentUrl: json['attachmentUrl'],
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      votes: json['votes'] ?? 0,
      totalCitizens: (json['totalCitizensInLocality'] as num?)?.toInt() ?? 100,
      milestones: (json['milestones'] as List?)?.map((e) => ProposalMilestone.fromJson(e)).toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'projectId': projectId,
    'companyId': companyId,
    'companyName': companyName,
    'description': description,
    'attachmentUrl': attachmentUrl,
    'amount': amount,
    'milestones': milestones.map((e) => e.toJson()).toList(),
  };
  
  double get percentage => totalCitizens == 0 ? 0 : votes / totalCitizens;
  bool get isWinner => percentage >= 0.8;
}

