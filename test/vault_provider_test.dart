import 'package:flutter_test/flutter_test.dart';
import 'package:papertrail/providers/vault_provider.dart';
import 'package:papertrail/models/document_model.dart';

void main() {
  group('VaultProvider Tests', () {
    late VaultProvider vaultProvider;

    setUp(() {
      vaultProvider = VaultProvider();
    });

    test('Initial Life Readiness Score should be 0', () {
      expect(vaultProvider.lifeReadinessScore, 0.0);
    });

    test('Adding a verified document increases score', () {
      vaultProvider.addDocument(Document(
        id: '1',
        name: 'Test SSN',
        type: DocumentType.ssn,
        isVerified: true,
        infoSnippet: 'Test',
      ));
      
      // Total required docs is 9 (3 milestones x 3 docs)
      expect(vaultProvider.lifeReadinessScore, 1/9);
    });

    test('Missing keys calculation works', () {
      final initialMissingCount = vaultProvider.missingKeys.length;
      expect(initialMissingCount, 9);

      vaultProvider.addDocument(Document(
        id: '1',
        name: 'Test SSN',
        type: DocumentType.ssn,
        isVerified: true,
        infoSnippet: 'Test',
      ));

      expect(vaultProvider.missingKeys.length, initialMissingCount - 1);
      expect(vaultProvider.missingKeys.contains(DocumentType.ssn), false);
    });
  });
}
