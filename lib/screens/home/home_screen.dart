import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';
import 'package:gerador_senhas/widgets/app_bar.dart';

class PasswordScreen extends StatelessWidget {
  PasswordScreen({super.key});

  final User? user = FirebaseAuth.instance.currentUser;

 
  final CollectionReference _passwordsCollection = FirebaseFirestore.instance
      .collection('passwords');

  //msg dependendo da acao do usuario
  void _showSnackbar(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _deletePassword(String docId, BuildContext context) async {
    try {
      await _passwordsCollection.doc(docId).delete();
      _showSnackbar(context, 'Senha excluída com sucesso!', Colors.red);
    } catch (e) {
      _showSnackbar(context, 'Erro ao excluir a senha.', Colors.red);
    }
  }

  Future<void> _signOut(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    if (context.mounted) {
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }


  Widget _buildMinhasSenhas() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          width: double.infinity,
          height: 60,
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: const Center(
            child: Text(
              "Minhas Senhas",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
        ),
        const Divider(
          height: 1,
          thickness: 1,
          color: Colors.grey,
          indent: 16,
          endIndent: 16,
        ),
      ],
    );
  }

  Widget _buildEmailBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Align(
        alignment: Alignment.centerRight,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.email, size: 18, color: Colors.black),
            const SizedBox(width: 4),
            Text(
              user?.email ?? 'Usuário Desconhecido',
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPremiumBanner() {
    return Container(
      width: double.infinity,
      height: 110,
      child: Image.asset('assets/banner.png', fit: BoxFit.fill),
    );
  }

    //mostra as senhas da lista
  Widget _buildPasswordItem(DocumentSnapshot doc, BuildContext context) {
    final data = doc.data() as Map<String, dynamic>;
    final title = data['title'] ?? 'Sem título';
    final password = data['password'] ?? '';

    //mostra a senha de acordo com o isvisible
    final isVisibleNotifier = ValueNotifier<bool>(false);

    return ValueListenableBuilder<bool>(
      valueListenable: isVisibleNotifier,
      builder: (context, isVisible, _) {
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          leading: IconButton(
            icon: Icon(
              isVisible ? Icons.visibility : Icons.visibility_off,
              color: const Color.fromARGB(255, 176, 174, 174),
            ),
            onPressed: () {
              isVisibleNotifier.value = !isVisibleNotifier.value;
            },
          ),
          title: Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            isVisible ? password : '••••••••••••••••',
            style: const TextStyle(fontSize: 14, color: Colors.grey),
          ),
          trailing: IconButton(
            icon: const Icon(Icons.delete, color: Colors.redAccent),
            onPressed: () => _deletePassword(doc.id, context),
          ),
          onTap: () {
            Clipboard.setData(ClipboardData(text: password));
            _showSnackbar(context, 'Senha copiada!', Colors.blue);
          },
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Gerador de Senhas',
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            color: Colors.white,
            onPressed: () => _signOut(context),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildEmailBanner(context),
          _buildPremiumBanner(),
          //lista senhas
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              //filtra o user atual
              stream: _passwordsCollection
                  .where('userId', isEqualTo: user?.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      "Erro ao carregar senhas",
                      style: const TextStyle(color: Colors.red),
                    ),
                  );
                }

                final docs = snapshot.data!.docs;

                if (docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Lottie.asset(
                          'assets/lottie/sem_registros.json',
                          width: 200,
                          height: 200,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          "Nenhuma senha salva",
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          "Adicione uma senha para começar!",
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  children: [
                    _buildMinhasSenhas(),
                    Expanded(
                      child: ListView.builder(
                        itemCount: docs.length,
                        itemBuilder: (_, index) {
                          return Column(
                            children: [
                              _buildPasswordItem(docs[index], context),
                              const Divider(
                                height: 1,
                                thickness: 1,
                                color: Colors.grey,
                                indent: 16,
                                endIndent: 16,
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).pushNamed('/criar');
        },
        backgroundColor: const Color.fromARGB(255, 60, 137, 62),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        foregroundColor: Colors.white,

        child: const Icon(Icons.add),
      ),
    );
  }
}
