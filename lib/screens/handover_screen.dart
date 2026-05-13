import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../providers/vault_provider.dart';
import '../theme.dart';
import '../widgets/glass_card.dart';
import '../models/document_model.dart';

class HandoverScreen extends StatefulWidget {
  const HandoverScreen({super.key});

  @override
  State<HandoverScreen> createState() => _HandoverScreenState();
}

class _HandoverScreenState extends State<HandoverScreen> {
  bool _isScanning = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('HANDOVER PROTOCOL'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const GlassCard(
              child: Text(
                'Safely transfer digital documents between devices using the secure handshake protocol.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: 32),
            Expanded(
              child: _isScanning ? _buildScanner() : _buildSelection(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelection(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _HandoverActionCard(
          title: 'RECEIVE DOCUMENT',
          subtitle: 'Scan a QR code from another device',
          icon: Icons.qr_code_scanner,
          onTap: () => setState(() => _isScanning = true),
        ),
        const SizedBox(height: 24),
        _HandoverActionCard(
          title: 'SEND DOCUMENT',
          subtitle: 'Generate a secure transfer code',
          icon: Icons.send_rounded,
          onTap: () => _showSendPicker(context),
        ),
      ],
    );
  }

  Widget _buildScanner() {
    return Column(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: MobileScanner(
              onDetect: (capture) {
                final List<Barcode> barcodes = capture.barcodes;
                for (final barcode in barcodes) {
                  if (barcode.rawValue != null) {
                    context.read<VaultProvider>().processHandoverPayload(barcode.rawValue!);
                    Navigator.pop(context); // Close handover screen
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Document Received Successfully!')),
                    );
                    break;
                  }
                }
              },
            ),
          ),
        ),
        const SizedBox(height: 24),
        TextButton(
          onPressed: () => setState(() => _isScanning = false),
          child: const Text('CANCEL SCANNING', style: TextStyle(color: AppColors.accent)),
        ),
      ],
    );
  }

  void _showSendPicker(BuildContext context) {
    final vault = context.read<VaultProvider>();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => GlassCard(
        borderRadius: 0,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text('SELECT DOCUMENT TO SEND', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: vault.documents.length,
                itemBuilder: (context, index) {
                  final doc = vault.documents[index];
                  return ListTile(
                    title: Text(doc.name),
                    trailing: const Icon(Icons.chevron_right, color: AppColors.accent),
                    onTap: () {
                      Navigator.pop(context);
                      _showQR(context, doc);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showQR(BuildContext context, Document doc) {
    final payload = context.read<VaultProvider>().generateHandoverPayload(doc);
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('SEND ${doc.name.toUpperCase()}', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: QrImageView(
                  data: payload,
                  version: QrVersions.auto,
                  size: 200.0,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Ask the recipient to scan this code with their Paper Trail app.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('CLOSE', style: TextStyle(color: AppColors.accent)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HandoverActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _HandoverActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.accent.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.accent, size: 28),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.1)),
                Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
