import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/l10n.dart';
import 'common.dart';

/// Short name of a payment method ('Telebirr', 'CBE').
String paymentMethodName(Object? method) =>
    method == 'telebirr' ? 'Telebirr' : 'CBE';

/// Badge colours and icon for a payment method.
Widget paymentMethodMark(Object? method, {double size = 40}) {
  final telebirr = method == 'telebirr';
  return Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: telebirr ? const Color(0xffe3f0fb) : const Color(0xfff3e9f7),
      borderRadius: BorderRadius.circular(size * .3),
    ),
    child: Icon(
      telebirr
          ? Icons.account_balance_wallet_outlined
          : Icons.account_balance_outlined,
      color: telebirr ? const Color(0xff1666a8) : const Color(0xff6b2c86),
      size: size * .5,
    ),
  );
}

/// One of Koo's accounts that owners pay into: method, number (with a copy
/// button) and the name it is registered under.
class PaymentAccountTile extends StatelessWidget {
  const PaymentAccountTile({super.key, required this.account, this.dense});
  final Map account;

  /// Smaller, for the payment dialog.
  final bool? dense;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final number = '${account['accountNumber'] ?? ''}';
    final name = paymentMethodName(account['method']);
    final small = dense == true;
    return Container(
      padding: EdgeInsets.all(small ? 10 : 14),
      decoration: BoxDecoration(
        color: small ? const Color(0xfff3f5f4) : Colors.white,
        borderRadius: BorderRadius.circular(small ? 14 : 20),
      ),
      child: Row(
        children: [
          paymentMethodMark(account['method'], size: small ? 34 : 40),
          SizedBox(width: small ? 10 : 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: muted,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SelectableText(
                  number,
                  style: TextStyle(
                    color: ink,
                    fontSize: small ? 15 : 17,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .3,
                  ),
                ),
                if ('${account['accountName'] ?? ''}'.isNotEmpty)
                  Text(
                    '${account['accountName']}',
                    style: const TextStyle(color: muted, fontSize: 12),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.paymentCopy,
            icon: const Icon(Icons.copy_rounded, size: 20),
            color: green,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: number));
              if (context.mounted) {
                showMessage(context, l10n.paymentCopied(name));
              }
            },
          ),
        ],
      ),
    );
  }
}
