class Milestone {
  final int id;
  final String name;
  final String description;
  final int percentage;
  final double? amount;
  final String projectedCompletionDate;
  final String? actualCompletionDate;
  final String status; // PENDING, IN_PROGRESS, COMPLETED, VALIDATING, VALIDATED
  final int positiveVotes;
  final int negativeVotes;

  Milestone({
    required this.id,
    required this.name,
    required this.description,
    required this.percentage,
    this.amount,
    required this.projectedCompletionDate,
    this.actualCompletionDate,
    required this.status,
    this.positiveVotes = 0,
    this.negativeVotes = 0,
  });

  factory Milestone.fromJson(Map<String, dynamic> json) {
    return Milestone(
      id: json['id'],
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      percentage: json['percentage'] ?? 0,
      amount: (json['amount'] as num?)?.toDouble(),
      projectedCompletionDate: json['estimatedCompletionDate'] ?? '',
      actualCompletionDate: json['actualCompletionDate'],
      status: json['status'] ?? 'PENDING',
      positiveVotes: json['positiveVotes'] ?? 0,
      negativeVotes: json['negativeVotes'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'percentage': percentage,
      'amount': amount,
      'estimatedCompletionDate': projectedCompletionDate,
    };
  }
}
