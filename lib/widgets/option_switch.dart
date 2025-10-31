import 'package:flutter/material.dart';
//criacao do swtich
class OptionSwitch extends StatelessWidget {
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;
  final IconData? icon;

  const OptionSwitch({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      // icone? ---- texto ----- icne
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(children: [
            if (icon != null)
              Icon(icon, color: Colors.green.shade700, size: 20),
            const SizedBox(width: 8),
            Text(title, style: const TextStyle(fontSize: 16)),
          ]),
          Switch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: const Color.fromARGB(255, 59, 124, 95),
          ),
        ],
      ),
    );
  }
}
