import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/document_model.dart';
import '../models/milestone_model.dart';

class VaultProvider with ChangeNotifier {
  final List<Document> _documents = [];
  bool _isScanning = false;

  bool get isScanning => _isScanning;

  final List<Milestone> _milestones = [
    Milestone(
      id: 'm1',
      title: 'The Career Starter',
      description: 'Documents needed for your first employment.',
      requiredDocumentTypes: [DocumentType.ssn, DocumentType.idCard, DocumentType.workPermit],
      reward: MilestoneReward(
        title: 'Tax Basics',
        description: 'Understand how withholding and returns work.',
        icon: '📄',
      ),
    ),
    Milestone(
      id: 'm2',
      title: 'The Open Road',
      description: 'Everything you need to get behind the wheel.',
      requiredDocumentTypes: [DocumentType.learnerPermit, DocumentType.insurance, DocumentType.proofOfResidence],
      reward: MilestoneReward(
        title: 'Gas & Maintenance',
        description: 'Tips for keeping your car running and your wallet full.',
        icon: '🚗',
      ),
    ),
    Milestone(
      id: 'm3',
      title: 'The World Traveler',
      description: 'Major life documents for full autonomy.',
      requiredDocumentTypes: [DocumentType.birthCertificate, DocumentType.passport, DocumentType.immunizationRecord],
      reward: MilestoneReward(
        title: 'Travel Safety',
        description: 'Guide to currency exchange and staying safe abroad.',
        icon: '✈️',
      ),
    ),
  ];

  List<Document> get documents => [..._documents];
  List<Milestone> get milestones => [..._milestones];

  double get lifeReadinessScore {
    int totalRequired = _milestones.fold(0, (sum, m) => sum + m.requiredDocumentTypes.length);
    int uniqueCollected = 0;
    
    // Create a set of all required types to avoid double counting across milestones (though here they are unique)
    Set<DocumentType> allRequired = _milestones.expand((m) => m.requiredDocumentTypes).toSet();
    
    uniqueCollected = allRequired.where((type) => _documents.any((doc) => doc.type == type && doc.isVerified)).length;
    
    return totalRequired == 0 ? 0.0 : (uniqueCollected / totalRequired).clamp(0.0, 1.0);
  }

  List<DocumentType> get missingKeys {
    Set<DocumentType> allRequired = _milestones.expand((m) => m.requiredDocumentTypes).toSet();
    Set<DocumentType> collectedTypes = _documents
        .where((doc) => doc.isVerified)
        .map((doc) => doc.type)
        .toSet();
        
    return allRequired.where((type) => !collectedTypes.contains(type)).toList();
  }

  void addDocument(Document doc) {
    if (_documents.any((d) => d.type == doc.type && d.isVerified)) {
      return;
    }
    _documents.add(doc);
    notifyListeners();
  }

  Future<void> scanDocument(DocumentType type) async {
    if (_isScanning) return;
    if (_documents.any((d) => d.type == type && d.isVerified)) return;

    _isScanning = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));
    
    final newDoc = Document(
      id: DateTime.now().toString(),
      name: _getDocName(type),
      type: type,
      isVerified: true,
      expirationDate: DateTime.now().add(const Duration(days: 365)),
      infoSnippet: _getDocSnippet(type),
    );
    
    addDocument(newDoc);
    _isScanning = false;
    notifyListeners();
  }

  // Handover Logic
  String generateHandoverPayload(Document doc) {
    final data = {
      'id': doc.id,
      'name': doc.name,
      'type': doc.type.name,
      'isVerified': true,
      'expirationDate': doc.expirationDate?.toIso8601String(),
      'infoSnippet': doc.infoSnippet,
      'secureLink': 'https://vault.papertrail.app/files/temp_${doc.id}',
    };
    return jsonEncode(data);
  }

  void processHandoverPayload(String jsonPayload) {
    try {
      final data = jsonDecode(jsonPayload);
      final type = DocumentType.values.firstWhere((e) => e.name == data['type']);
      
      final newDoc = Document(
        id: data['id'] ?? DateTime.now().toString(),
        name: data['name'],
        type: type,
        isVerified: true,
        expirationDate: data['expirationDate'] != null ? DateTime.parse(data['expirationDate']) : null,
        infoSnippet: data['infoSnippet'],
        filePath: data['secureLink'], // In a real app, this would trigger a download
      );
      
      addDocument(newDoc);
    } catch (e) {
      debugPrint('Handover Error: $e');
    }
  }

  String _getDocName(DocumentType type) {
    switch (type) {
      case DocumentType.passport: return 'Passport';
      case DocumentType.idCard: return 'ID Card';
      case DocumentType.bankAccount: return 'Bank Account';
      case DocumentType.ssn: return 'Social Security Card';
      case DocumentType.learnerPermit: return 'Learner\'s Permit';
      case DocumentType.insurance: return 'Insurance';
      case DocumentType.visionTest: return 'Vision Test';
      case DocumentType.birthCertificate: return 'Birth Certificate';
      case DocumentType.taxForm: return 'Tax Form';
      case DocumentType.workPermit: return 'Work Permit';
      case DocumentType.proofOfResidence: return 'Proof of Residence';
      case DocumentType.immunizationRecord: return 'Immunization Record';
    }
  }

  String _getDocSnippet(DocumentType type) {
    switch (type) {
      case DocumentType.passport: return 'Essential for international travel and secondary identification.';
      case DocumentType.idCard: return 'Your primary government-issued identification.';
      case DocumentType.bankAccount: return 'Needed for direct deposit of your paycheck.';
      case DocumentType.ssn: return 'Required for employment and tax identification in the US.';
      case DocumentType.learnerPermit: return 'Your first step towards legal driving independence.';
      case DocumentType.insurance: return 'Financial protection for yourself and others on the road.';
      case DocumentType.visionTest: return 'Proof that you meet the visual requirements for driving.';
      case DocumentType.birthCertificate: return 'Primary proof of citizenship and identity.';
      case DocumentType.taxForm: return 'Required for filing annual taxes and potential refunds.';
      case DocumentType.workPermit: return 'Proof of legal eligibility to work.';
      case DocumentType.proofOfResidence: return 'Utility bill or lease confirming your address.';
      case DocumentType.immunizationRecord: return 'Medical history of vaccinations for school/travel.';
    }
  }
}
