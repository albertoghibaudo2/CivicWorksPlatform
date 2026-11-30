class ProjectChangeRequest {
  final int? id;
  final int projectId;
  final int? milestoneId;
  final String type; // BUDGET, TIMELINE, BOTH
  final double? originalBudget;
  final double? proposedBudget;
  final String? originalDate;
  final String? proposedDate;
  final String reason;
  final String status; // PENDING, APPROVED, REJECTED
  final int positiveVotes;
  final int negativeVotes;

  ProjectChangeRequest({
    this.id,
    required this.projectId,
    this.milestoneId,
    required this.type,
    this.originalBudget,
    this.proposedBudget,
    this.originalDate,
    this.proposedDate,
    required this.reason,
    this.status = 'PENDING',
    this.positiveVotes = 0,
    this.negativeVotes = 0,
  });

  factory ProjectChangeRequest.fromJson(Map<String, dynamic> json) {
    return ProjectChangeRequest(
      id: json['id'],
      projectId: json['projectId'],
      milestoneId: json['milestoneId'],
      type: json['type'],
      originalBudget: json['originalBudget']?.toDouble(),
      proposedBudget: json['proposedBudget']?.toDouble(),
      originalDate: json['originalDate'],
      proposedDate: json['proposedDate'],
      reason: json['reason'] ?? '',
      status: json['status'] ?? 'PENDING',
      positiveVotes: json['positiveVotes'] ?? 0,
      negativeVotes: json['negativeVotes'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'projectId': projectId,
      'milestoneId': milestoneId,
      'type': type,
      'originalBudget': originalBudget,
      'proposedBudget': proposedBudget,
      'originalDate': originalDate,
      'proposedDate': proposedDate,
      'reason': reason,
      'status': status,
    };
  }
}
