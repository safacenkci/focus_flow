import 'package:flutter/material.dart';
import '../../../../features/premium/data/purchase_manager.dart';
import '../../../../injection_container.dart';

class PaywallDialog extends StatelessWidget {
  const PaywallDialog({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('🌟 Premium\'a Yükselt'),
      content: const Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          ListTile(
            leading: Icon(Icons.bar_chart, color: Colors.purple),
            title: Text('Gelişmiş İstatistikler'),
          ),
          ListTile(
            leading: Icon(Icons.tune, color: Colors.purple),
            title: Text('Özelleştirilebilir Süreler'),
          ),
          ListTile(
            leading: Icon(Icons.music_note, color: Colors.purple),
            title: Text('Odaklanma Sesleri'),
          ),
          ListTile(
            leading: Icon(Icons.dark_mode, color: Colors.purple),
            title: Text('AMOLED Karanlık Mod'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('İptal'),
        ),
        ElevatedButton(
          onPressed: () async {
            final manager = sl<PurchaseManager>();
            final success = await manager.buyPremium();
            if (success) {
              if (context.mounted) {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Premium\'a Hoş Geldiniz!')),
                );
              }
            }
          },
          child: const Text('Premium\'a Geç'),
        ),
      ],
    );
  }
}
