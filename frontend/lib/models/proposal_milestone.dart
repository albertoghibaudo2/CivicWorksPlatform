class ProposalMilestone {
  final int? id;
  final String name;
  final String description;
  final double amount;
  final int durationDays;
  final String? attachmentUrl;
  final String status; // PENDING, IN_PROGRESS, COMPLETED, VALIDATING, VALIDATED
  final String? evidenceUrl;
  final int positiveVotes;
  final int negativeVotes;

  ProposalMilestone({
    this.id, required this.name, required this.description,
    required this.amount, required this.durationDays, this.attachmentUrl,
    this.status = 'PENDING', this.evidenceUrl,
    this.positiveVotes = 0, this.negativeVotes = 0
  });

  factory ProposalMilestone.fromJson(Map<String, dynamic> json) {
    return ProposalMilestone(
      id: json['id'],
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      durationDays: json['durationDays'] ?? 0,
      attachmentUrl: json['attachmentUrl'],
      status: json['status'] ?? 'PENDING',
      evidenceUrl: json['evidenceUrl'],
      positiveVotes: json['positiveVotes'] ?? 0,
      negativeVotes: json['negativeVotes'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'amount': amount,
    'durationDays': durationDays,
    'attachmentUrl': attachmentUrl,
    'status': status,
    'evidenceUrl': evidenceUrl,
    'positiveVotes': positiveVotes,
    'negativeVotes': negativeVotes,
  };
}
