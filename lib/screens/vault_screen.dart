import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:ui';
import '../providers/vault_provider.dart';
import '../theme.dart';
import '../widgets/glass_card.dart';
import '../models/document_model.dart';

class VaultScreen extends StatelessWidget {
  const VaultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vault = context.watch<VaultProvider>();
    final docs = vault.documents;

    if (docs.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline, size: 64, color: Colors.white10),
            SizedBox(height: 16),
            Text('Your vault is empty.', style: TextStyle(color: AppColors.textSecondary)),
            Text('Add documents from the Dashboard.', style: TextStyle(color: Colors.white24, fontSize: 12)),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(24.0, 24.0, 24.0, 120.0), // Large bottom padding for FAB/Nav overlap
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.8,
      ),
      itemCount: docs.length,
      itemBuilder: (context, index) {
        final doc = docs[index];
        return GlassCard(
          onTap: () => _showDocumentDetails(context, doc),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(_getIconForType(doc.type), color: AppColors.accent, size: 20),
                  if (doc.isVerified)
                    const Icon(Icons.verified, color: Colors.blue, size: 16),
                ],
              ),
              const Spacer(),
              Text(
                doc.name,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 4),
              if (doc.expirationDate != null)
                Text(
                  'Exp: ${doc.expirationDate!.year}',
                  style: TextStyle(
                    fontSize: 10,
                    color: doc.isExpiringSoon ? AppColors.accent : AppColors.textSecondary,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _showDocumentDetails(BuildContext context, Document doc) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.black.withAlpha(204),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            border: Border.all(color: AppColors.glassBorder, width: 0.5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                doc.name,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: AppColors.accent,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              const Text(
                'WHY DO I NEED THIS?',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                doc.infoSnippet,
                style: const TextStyle(fontSize: 16, height: 1.5),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text('GOT IT', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getIconForType(DocumentType type) {
    switch (type) {
      case DocumentType.passport: return Icons.public;
      case DocumentType.idCard: return Icons.badge;
      case DocumentType.bankAccount: return Icons.account_balance;
      case DocumentType.ssn: return Icons.security;
      case DocumentType.learnerPermit: return Icons.drive_eta;
      case DocumentType.insurance: return Icons.verified_user;
      case DocumentType.visionTest: return Icons.visibility;
      case DocumentType.birthCertificate: return Icons.child_care;
      case DocumentType.taxForm: return Icons.description;
      case DocumentType.workPermit: return Icons.work_outline;
      case DocumentType.proofOfResidence: return Icons.home_outlined;
      case DocumentType.immunizationRecord: return Icons.medical_services_outlined;
    }
  }
}
