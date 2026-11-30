class Project {
  final int? id;
  final String title;
  final String description;
  final double latitude;
  final double longitude;
  final String scope;
  final String country;
  final String zone; 
  final String status;
  final int approvalVotes;
  final int validationPositiveVotes;
  final int validationNegativeVotes;
  final double budgetRequired;
  final double budgetCollected;
  final int? currentMilestoneIndex;
  final int? proposerId;
  final int sponsorsCount;
  final List<String> tags;

  Project({
    this.id, required this.title, required this.description,
    required this.latitude, required this.longitude,
    this.scope = 'LOCAL',
    required this.country, required this.zone, required this.status, required this.approvalVotes,
    this.validationPositiveVotes = 0,
    this.validationNegativeVotes = 0,
    this.budgetRequired = 0.0,
    this.budgetCollected = 0.0,
    this.currentMilestoneIndex,
    this.proposerId,
    this.sponsorsCount = 0,
    this.tags = const [],
    this.targetPopulation = 0,
    this.targetVotes = 0,
  });

  final int targetPopulation;
  final int targetVotes;

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      id: json['id'],
      title: json['title'],
      description: json['description'] ?? '',
      latitude: json['latitude'] ?? 0.0,
      longitude: json['longitude'] ?? 0.0,
      scope: json['scope'] ?? 'LOCAL',
      country: json['country'] ?? 'Argentina',
      zone: json['zone'] ?? '',
      status: json['status'] ?? 'PROPOSED',
      approvalVotes: json['approvalVotes'] ?? 0,
      validationPositiveVotes: json['validationPositiveVotes'] ?? 0,
      validationNegativeVotes: json['validationNegativeVotes'] ?? 0,
      budgetRequired: (json['budgetRequired'] as num?)?.toDouble() ?? 0.0,
      budgetCollected: (json['budgetCollected'] as num?)?.toDouble() ?? 0.0,
      currentMilestoneIndex: json['currentMilestoneIndex'],
      proposerId: json['proposerId'],
      sponsorsCount: json['sponsorsCount'] ?? 0,
      tags: json['tags'] != null ? List<String>.from(json['tags']) : [],
      targetPopulation: json['targetPopulation'] ?? 0,
      targetVotes: json['targetVotes'] ?? 0,
    );
  }
}
