import 'package:flutter/material.dart';
import '../../data/purchase_manager.dart';
import '../../../../injection_container.dart';

class PaywallWidget extends StatelessWidget {
  const PaywallWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            '🚀 Premium\'u Aç',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          _buildFeatureRow(
              Icons.bar_chart, 'Gelişmiş İstatistikler & Grafikler'),
          _buildFeatureRow(
              Icons.music_note, 'Odaklanma Sesleri & Beyaz Gürültü'),
          _buildFeatureRow(Icons.timer, 'Özelleştirilebilir Süreler'),
          _buildFeatureRow(Icons.dark_mode, 'AMOLED Karanlık Mod'),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _buildPlanCard('Aylık', '₺99/ay', false),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildPlanCard('Yıllık', '₺799/yıl', true),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () async {
              final manager = sl<PurchaseManager>();
              final success = await manager.buyPremium();
              if (success && context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Premium\'a Hoş Geldiniz!')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Şimdi Abone Ol',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Satın Alımları Geri Yükle'),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.deepPurple),
          const SizedBox(width: 12),
          Text(text, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildPlanCard(String title, String price, bool recommended) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(
          color: recommended ? Colors.deepPurple : Colors.grey.shade300,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(12),
        color: recommended ? Colors.deepPurple.withValues(alpha: 0.05) : null,
      ),
      child: Column(
        children: [
          if (recommended)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: Colors.deepPurple,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text('EN İYİ FİYAT',
                  style: TextStyle(color: Colors.white, fontSize: 10)),
            ),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(price,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}
