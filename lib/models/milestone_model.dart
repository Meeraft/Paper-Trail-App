import 'document_model.dart';

class MilestoneReward {
  final String title;
  final String description;
  final String icon;

  MilestoneReward({
    required this.title,
    required this.description,
    required this.icon,
  });
}

class Milestone {
  final String id;
  final String title;
  final List<DocumentType> requiredDocumentTypes;
  final String description;
  final MilestoneReward reward;

  Milestone({
    required this.id,
    required this.title,
    required this.requiredDocumentTypes,
    required this.description,
    required this.reward,
  });

  double calculateProgress(List<Document> vaultDocs) {
    if (requiredDocumentTypes.isEmpty) return 1.0;
    
    int collectedCount = requiredDocumentTypes.where((type) {
      return vaultDocs.any((doc) => doc.type == type && doc.isVerified);
    }).length;
    
    return collectedCount / requiredDocumentTypes.length;
  }

  bool isAchieved(List<Document> vaultDocs) {
    return calculateProgress(vaultDocs) >= 1.0;
  }
}
