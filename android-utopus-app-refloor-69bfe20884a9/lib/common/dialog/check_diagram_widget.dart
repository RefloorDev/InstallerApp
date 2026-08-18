import 'package:flutter/material.dart';

class CheckDiagramWidget extends StatelessWidget {
  const CheckDiagramWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade400, width: 1.5),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 6, offset: const Offset(0, 2))],
      ),
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: name + check number
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('Jane Checkholder', style: TextStyle(fontSize: 8, color: Colors.black87, fontWeight: FontWeight.bold)),
                  Text('123 Main St.', style: TextStyle(fontSize: 7, color: Colors.black54)),
                  Text('Anytown, USA 12345', style: TextStyle(fontSize: 7, color: Colors.black54)),
                ],
              ),
              const Text('0000', style: TextStyle(fontSize: 11, color: Colors.black87, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 6),
          // Date row
          Align(
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text('DATE ', style: TextStyle(fontSize: 7.5, color: Colors.black54)),
                Container(width: 55, height: 0.5, color: Colors.black45),
                const Text('  20', style: TextStyle(fontSize: 7.5, color: Colors.black54)),
                Container(width: 20, height: 0.5, color: Colors.black45),
              ],
            ),
          ),
          const SizedBox(height: 6),
          // Pay to the order of
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text('PAY TO THE\nORDER OF ', style: TextStyle(fontSize: 7.5, color: Colors.black54)),
              Expanded(child: Container(height: 0.5, color: Colors.black45)),
              const SizedBox(width: 4),
              const Text('\$', style: TextStyle(fontSize: 9, color: Colors.black54)),
              Container(
                width: 48,
                height: 16,
                decoration: BoxDecoration(border: Border.all(color: Colors.black45, width: 0.5)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: Container(height: 0.5, color: Colors.black45)),
              const SizedBox(width: 4),
              const Text(' DOLLARS ', style: TextStyle(fontSize: 7.5, color: Colors.black54)),
              const Icon(Icons.lock_outline, size: 9, color: Colors.black38),
            ],
          ),
          const SizedBox(height: 8),
          // Memo + signature
          Row(
            children: [
              const Text('MEMO ', style: TextStyle(fontSize: 7.5, color: Colors.black54)),
              Container(width: 70, height: 0.5, color: Colors.black45),
              const Spacer(),
              Container(width: 80, height: 0.5, color: Colors.black45),
            ],
          ),
          const SizedBox(height: 8),
          // MICR row with bracket labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              _MicrLabel(numbers: '|:0 1 2 3 4 5 6 7 8 9|:', label: 'Routing\nNumber'),
              SizedBox(width: 4),
              _MicrLabel(numbers: '0 1 2 3 4 5 6 7 8 9:', label: 'Account\nNumber'),
              SizedBox(width: 4),
              _MicrLabel(numbers: '1 2 3 4', label: 'Check\nNumber'),
            ],
          ),
        ],
      ),
    );
  }
}

class _MicrLabel extends StatelessWidget {
  final String numbers;
  final String label;
  const _MicrLabel({required this.numbers, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          decoration: const BoxDecoration(
            border: Border(
              left: BorderSide(color: Color(0xFF1565C0), width: 1.5),
              right: BorderSide(color: Color(0xFF1565C0), width: 1.5),
              bottom: BorderSide(color: Color(0xFF1565C0), width: 1.5),
            ),
          ),
          child: Text(numbers, style: const TextStyle(fontSize: 7, color: Colors.black87, fontFamily: 'monospace')),
        ),
        Container(width: 1, height: 6, color: const Color(0xFF1565C0)),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 7.5, color: Color(0xFF1565C0), fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
