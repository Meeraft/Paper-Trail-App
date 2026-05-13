import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import '../providers/vault_provider.dart';
import '../models/milestone_model.dart';
import '../theme.dart';
import '../widgets/glass_card.dart';

class MilestonesScreen extends StatefulWidget {
  const MilestonesScreen({super.key});

  @override
  State<MilestonesScreen> createState() => _MilestonesScreenState();
}

class _MilestonesScreenState extends State<MilestonesScreen> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vault = context.watch<VaultProvider>();
    final milestones = vault.milestones;

    return Stack(
      children: [
        ListView.separated(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
          itemCount: milestones.length,
          separatorBuilder: (_, __) => const SizedBox(height: 24),
          itemBuilder: (context, index) {
            final milestone = milestones[index];
            final progress = milestone.calculateProgress(vault.documents);
            final isAchieved = progress >= 1.0;

            return _MilestoneCard(
              milestone: milestone,
              progress: progress,
              isAchieved: isAchieved,
              onAchieved: () {
                _confettiController.play();
              },
            );
          },
        ),
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            colors: const [AppColors.accent, Colors.white, Colors.yellow],
          ),
        ),
      ],
    );
  }
}

class _MilestoneCard extends StatelessWidget {
  final Milestone milestone;
  final double progress;
  final bool isAchieved;
  final VoidCallback onAchieved;

  const _MilestoneCard({
    required this.milestone,
    required this.progress,
    required this.isAchieved,
    required this.onAchieved,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: isAchieved ? 1.0 : 0.6,
      child: Container(
        decoration: isAchieved
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent.withOpacity(0.1),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
                border: Border.all(color: AppColors.accent, width: 1.5),
              )
            : null,
        child: GlassCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          milestone.title,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isAchieved ? AppColors.accent : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          milestone.description,
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  if (isAchieved)
                    IconButton(
                      icon: const Icon(Icons.celebration, color: AppColors.accent),
                      onPressed: onAchieved,
                    ),
                ],
              ),
              const SizedBox(height: 20),
              LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.white10,
                color: isAchieved ? AppColors.accent : AppColors.textSecondary,
                minHeight: 6,
                borderRadius: BorderRadius.circular(3),
              ),
              const SizedBox(height: 20),
              _buildRewardSection(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRewardSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isAchieved ? AppColors.accent.withOpacity(0.1) : Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Text(
            milestone.reward.icon,
            style: const TextStyle(fontSize: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'REWARD: ${milestone.reward.title}',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isAchieved ? AppColors.accent : AppColors.textSecondary,
                    letterSpacing: 1.1,
                  ),
                ),
                Text(
                  milestone.reward.description,
                  style: TextStyle(
                    fontSize: 11,
                    color: isAchieved ? AppColors.textPrimary : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (!isAchieved)
            const Icon(Icons.lock_outline, size: 16, color: AppColors.textSecondary),
        ],
      ),
    );
  }
}
