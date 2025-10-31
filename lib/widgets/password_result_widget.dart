import 'package:flutter/material.dart';

class PasswordResultWidget extends StatelessWidget {
  final String password;
  final bool isGenerated;
  final VoidCallback onCopy;

  const PasswordResultWidget({
    super.key,
    required this.password,
    required this.isGenerated,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor = const Color.fromARGB(255, 245, 240, 240);
    final Color textColor = const Color.fromARGB(255, 0, 0, 0);
    final String displayText = isGenerated ? password : 'Senha não informada';

    return Card(
      elevation: 10,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      shadowColor: Colors.black,
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
      color: backgroundColor,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Centraliza o texto da senha
            Expanded(
              child: Center(
                child: Text(
                  displayText,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: isGenerated ? 18.0 : 16.0,
                    fontWeight:
                        isGenerated ? FontWeight.bold : FontWeight.normal,
                    color: textColor,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
            // Ícone de copiar
            IconButton(
              onPressed: isGenerated ? onCopy : null,
              tooltip: 'Copiar Senha',
              icon: Container(
                decoration: const BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(8),
                child: const Icon(Icons.copy, color: Colors.white, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
