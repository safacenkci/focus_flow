import 'package:flutter/material.dart';
import '../../../../features/premium/data/purchase_manager.dart';
import '../../../../injection_container.dart';

class PaywallDialog extends StatelessWidget {
  const PaywallDialog({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('🌟 Upgrade to Premium'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          ListTile(
            leading: Icon(Icons.bar_chart, color: Colors.purple),
            title: Text('Advanced Statistics'),
          ),
          ListTile(
            leading: Icon(Icons.tune, color: Colors.purple),
            title: Text('Custom Durations'),
          ),
          ListTile(
            leading: Icon(Icons.music_note, color: Colors.purple),
            title: Text('Focus Sounds'),
          ),
          ListTile(
            leading: Icon(Icons.dark_mode, color: Colors.purple),
            title: Text('AMOLED Dark Mode'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            final manager = sl<PurchaseManager>();
            final success = await manager.buyPremium();
            if (success) {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Welcome to Premium!')),
              );
            }
          },
          child: const Text('Go Premium'),
        ),
      ],
    );
  }
}
