import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:gerador_senhas/widgets/app_bar.dart';
import 'package:gerador_senhas/services/password_service.dart';
import 'package:gerador_senhas/widgets/password_option_switch.dart';
import 'package:gerador_senhas/widgets/password_result_widget.dart';

class NewPasswordScreen extends StatefulWidget {
  const NewPasswordScreen({super.key});

  @override
  State<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends State<NewPasswordScreen> {
  double _passwordLength = 12.0;
  bool _includeLowercase = true;
  bool _includeUppercase = true;
  bool _includeNumbers = true;
  bool _includeSymbols = true;
  String _generatedPassword = '';
  bool _isLoading = false;
  bool _optionsExpanded = true; //pra mostrar as op

  final user = FirebaseAuth.instance.currentUser;


  Future<void> _generatePassword() async {
    if (!_includeLowercase &&
        !_includeUppercase &&
        !_includeNumbers &&
        !_includeSymbols) {
      _showSnackbar('Selecione pelo menos um tipo de caractere!', Colors.red);
      return;
    }

    setState(() {
      _isLoading = true;
      _generatedPassword = 'Gerando a senha';
    });

    try {
      final password = await PasswordService.generatePassword(
        length: _passwordLength.toInt(),
        includeLowercase: _includeLowercase,
        includeUppercase: _includeUppercase,
        includeNumbers: _includeNumbers,
        includeSymbols: _includeSymbols,
      );

      setState(() {
        _generatedPassword = password;
      });
    } catch (e) {
      _showSnackbar('Erro ao gerar senha: $e', Colors.red);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // salva no Firestore
  Future<void> _savePassword() async {
    if (_generatedPassword.isEmpty ||
        _generatedPassword.contains('informada') ||
        _generatedPassword.contains('Erro') ||
        _isLoading) {
      _showSnackbar('Gere uma senha válida antes de salvar.', Colors.orange);
      return;
    }

    if (user == null) {
      _showSnackbar(
        'Erro: Usuário não autenticado. Faça login novamente.',
        Colors.red,
      );
      return;
    }

    String? label = await _showLabelDialog();

    if (label != null && label.isNotEmpty) {
      try {
        final userId = user?.uid;
        if (userId == null) {
          _showSnackbar(
            'Usuário não autenticado. Faça login novamente.',
            Colors.red,
          );
          return;
        }
    //coloca a senha no ft
        await FirebaseFirestore.instance.collection('passwords').add({
          'title': label.trim(),
          'password': _generatedPassword,
          'userId': userId,
        });

        _showSnackbar('Senha "$label" salva com sucesso!', Colors.green);

        if (mounted) Navigator.of(context).pop();
      } catch (e) {
        _showSnackbar('Erro ao salvar: $e', Colors.red);
      }
    } else if (label != null) {
      _showSnackbar('O rótulo não pode ser vazio.', Colors.orange);
    }
  }

  void _showSnackbar(String message, Color color) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: color,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<String?> _showLabelDialog() {
    TextEditingController labelController = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Salvar Senha'),
          content: TextField(
            controller: labelController,
            autofocus: true,
            decoration: const InputDecoration(labelText: "Tipo da senha"),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () => Navigator.of(context).pop(null),
            ),
            ElevatedButton(
              child: const Text('Salvar'),
              onPressed: () => Navigator.of(context).pop(labelController.text),
            ),
          ],
        );
      },
    );
  }

@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: CustomAppBar(
      title: 'Gerador de Senhas',
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.of(context).pop(),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.info, color: Colors.white),
          onPressed: () {
          },
        ),
      ],
    ),
    body: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PasswordResultWidget(
            password: _generatedPassword,
            isGenerated: _generatedPassword.isNotEmpty &&
                !_isLoading &&
                !_generatedPassword.contains('informada') &&
                !_generatedPassword.contains('Erro'),
            onCopy: () {
              Clipboard.setData(ClipboardData(text: _generatedPassword));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Senha copiada para a área de transferência!'),
                ),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16.0, top: 8),
            child: Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  setState(() {
                    _optionsExpanded = !_optionsExpanded;
                  });
                },
                child: Text(
                  _optionsExpanded ? 'Ocultar opções' : 'Mostrar opções',
                  style: const TextStyle(
                    color: Color.fromARGB(255, 37, 74, 54),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 300),
            crossFadeState: _optionsExpanded
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            firstChild: PasswordOptionsWidget(
              passwordLength: _passwordLength,
              onLengthChanged: (val) => setState(() => _passwordLength = val),
              includeLower: _includeLowercase,
              includeUpper: _includeUppercase,
              includeNumbers: _includeNumbers,
              includeSymbols: _includeSymbols,
              onToggle: (val, type) {
                setState(() {
                  switch (type) {
                    case 'lower':
                      _includeLowercase = val;
                      break;
                    case 'upper':
                      _includeUppercase = val;
                      break;
                    case 'num':
                      _includeNumbers = val;
                      break;
                    case 'sym':
                      _includeSymbols = val;
                      break;
                  }
                });
              },
            ),
            secondChild: const SizedBox.shrink(),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: ElevatedButton(
              onPressed: _isLoading ? null : _generatePassword,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 50, 125, 106),
                padding: const EdgeInsets.symmetric(vertical: 16.0),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Gerar Senha',
                      style: TextStyle(
                        fontSize: 18.0,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 100),
        ],
      ),
    ),
    floatingActionButton: FloatingActionButton(
      onPressed: _savePassword,
      backgroundColor: const Color.fromARGB(255, 60, 137, 62),
      child: const Icon(Icons.save, color: Colors.white),
    ),
  );
}

}
