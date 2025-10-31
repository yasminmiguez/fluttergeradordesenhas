// lib/widgets/password_options_widget.dart
import 'package:flutter/material.dart';
import 'option_switch.dart';

class PasswordOptionsWidget extends StatelessWidget {
  final double passwordLength;
  final ValueChanged<double> onLengthChanged;
  final bool includeLower;
  final bool includeUpper;
  final bool includeNumbers;
  final bool includeSymbols;
  final Function(bool, String) onToggle;

  const PasswordOptionsWidget({
    super.key,
    required this.passwordLength,
    required this.onLengthChanged,
    required this.includeLower,
    required this.includeUpper,
    required this.includeNumbers,
    required this.includeSymbols,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('Tamanho da senha: ${passwordLength.toInt()}',
            style: const TextStyle(fontWeight: FontWeight.w500)),
        Slider(
          value: passwordLength,
          min: 4,
          max: 20,
          divisions: 16,
          label: passwordLength.toInt().toString(),
          activeColor: const Color.fromARGB(255, 50, 125, 106),
          onChanged: onLengthChanged,
        ),
        OptionSwitch(
          title: 'Incluir letras minúsculas',
          value: includeLower,
          // v - novo valor, lower - identificacao
          onChanged: (v) => onToggle(v, 'lower'),
        ),
        OptionSwitch(
          title: 'Incluir letras maiúsculas',
          value: includeUpper,
          onChanged: (v) => onToggle(v, 'upper'),
        ),
        OptionSwitch(
          title: 'Incluir números',
          value: includeNumbers,
          onChanged: (v) => onToggle(v, 'num'),
        ),
        OptionSwitch(
          title: 'Incluir símbolos',
          value: includeSymbols,
          onChanged: (v) => onToggle(v, 'sym'),
        ),
      ],
    );
  }
}
