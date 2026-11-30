class SocialPost {
  final String? id;
  final int projectId;
  final String authorName;
  final int authorId;
  final String content;
  final int timestamp;
  final String channel; 
  final List<String> imageUrls;
  
  // Budget Props
  final int? budgetProposalId;
  final String? budgetAmount;

  // Rich Media
  final String? documentUrl;
  final String? audioUrl;
  final String? videoUrl;
  final String mediaType; // TEXT, IMAGE, DOCUMENT, AUDIO, VIDEO, GIF

  // Tracking & Geo
  final int? milestoneId;
  final String? parentPostId;
  final double? latitude;
  final double? longitude;

  // Change Request
  final int? changeRequestId;

  SocialPost({
    required this.id, required this.projectId, required this.content,
    required this.authorName, required this.authorId, required this.timestamp, required this.channel,
    this.budgetProposalId, this.budgetAmount,
    this.imageUrls = const [], this.documentUrl, this.audioUrl, this.videoUrl, this.mediaType = 'TEXT',
    this.milestoneId, this.parentPostId, this.latitude, this.longitude,
    this.changeRequestId
  });

  factory SocialPost.fromJson(Map<String, dynamic> json) {
    return SocialPost(
      id: json['id'],
      projectId: json['projectId'],
      content: json['content'] ?? '',
      authorName: json['authorName'] ?? 'Anónimo',
      authorId: json['authorId'],
      timestamp: json['timestamp'],
      channel: json['channel'],
      budgetProposalId: json['budgetProposalId'],
      budgetAmount: json['budgetAmount'],
      imageUrls: List<String>.from(json['imageUrls'] ?? []),
      documentUrl: json['documentUrl'],
      audioUrl: json['audioUrl'],
      videoUrl: json['videoUrl'],
      mediaType: json['mediaType'] ?? 'TEXT',
      milestoneId: json['milestoneId'],
      parentPostId: json['parentPostId'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      changeRequestId: json['changeRequestId']
    );
  }
}
