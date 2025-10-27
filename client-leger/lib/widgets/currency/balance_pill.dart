import 'package:client_leger/services/singleton/service-locator.dart';
import 'package:client_leger/services/socket/socket_service.dart';
import 'package:flutter/material.dart';

class BalancePill extends StatefulWidget {
  const BalancePill({super.key});

  @override
  State<BalancePill> createState() => _BalancePillState();
}

class _BalancePillState extends State<BalancePill> {
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetch();
    // Listen to server balance updates to keep UI fresh
    SocketService.I.on('balanceUpdated', (data) {
      try {
        final b = (data is Map && data['balance'] is num)
            ? (data['balance'] as num).toInt()
            : null;
        if (b != null) {
          final current = ServiceLocator.userAccount.accountDetails.value;
          if (current != null) {
            ServiceLocator.userAccount.accountDetails.value = {
              ...current,
              'balance': b,
            };
          }
        }
      } catch (_) {}
    });
  }

  @override
  void dispose() {
    SocketService.I.off('balanceUpdated');
    super.dispose();
  }

  Future<void> _fetch() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ServiceLocator.userAccount.getBalance();
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Map<String, dynamic>?>(
      valueListenable: ServiceLocator.userAccount.accountDetails,
      builder: (context, details, _) {
        final balance = (details?['balance'] as num?)?.toInt();
        Widget content;
        if (_loading && balance == null) {
          content = const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          );
        } else if (_error != null && balance == null) {
          content = const Text('-- \$', style: TextStyle(color: Colors.white));
        } else {
          content = Text(
            '${balance ?? 0} \$',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontFamily: 'Papyrus',
              fontSize: 24,
            ),
          );
        }

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.7),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white24, width: 1),
          ),
          child: content,
        );
      },
    );
  }
}
