import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/vault_provider.dart';
import '../theme.dart';
import '../widgets/glass_card.dart';
import '../models/document_model.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vault = context.watch<VaultProvider>();
    final score = vault.lifeReadinessScore;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24.0, 24.0, 24.0, 100.0), // Added bottom padding
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 200,
                  height: 200,
                  child: CircularProgressIndicator(
                    value: score,
                    strokeWidth: 12,
                    backgroundColor: Colors.white10,
                    valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accent),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${(score * 100).toInt()}%',
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            fontSize: 48,
                            color: AppColors.accent,
                          ),
                    ),
                    const Text(
                      'Ready for Life',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
          _buildHowToSection(context),
          const SizedBox(height: 32),
          Text(
            'Missing Keys',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildMissingKeysList(vault, context),
        ],
      ),
    );
  }

  Widget _buildHowToSection(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline, color: AppColors.accent, size: 20),
              const SizedBox(width: 8),
              Text(
                'HOW IT WORKS',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: AppColors.accent,
                      letterSpacing: 1.2,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Collect your "Digital Keys" (important documents) to reach milestones. Tap a missing key below to simulate an OCR identity scan.',
            style: TextStyle(fontSize: 13, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildMissingKeysList(VaultProvider vault, BuildContext context) {
    final missing = vault.missingKeys;
    
    if (missing.isEmpty) {
      return const GlassCard(
        child: Text('All milestones achieved! You\'re fully prepared.'),
      );
    }

    return SizedBox(
      height: 120,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: missing.length,
        separatorBuilder: (context, index) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          final type = missing[index];
          return SizedBox(
            width: 160,
            child: GlassCard(
              onTap: vault.isScanning ? null : () => vault.scanDocument(type),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (vault.isScanning)
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accent),
                    )
                  else
                    const Icon(Icons.add_circle_outline, color: AppColors.accent),
                  const SizedBox(height: 8),
                  Text(
                    _getDocTypeName(type),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _getDocTypeName(DocumentType type) {
    return type.name.replaceAllMapped(RegExp(r'([A-Z])'), (match) => ' ${match.group(0)}').toUpperCase();
  }
}
