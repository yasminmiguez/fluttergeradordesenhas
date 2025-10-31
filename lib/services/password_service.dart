import 'dart:convert';
import 'package:http/http.dart' as http;

class PasswordService {
  static const _apiBase = 'https://safekey-api-a1bd9aa97953.herokuapp.com';
  static const _endpoint = '/generate';

  static Future<String> generatePassword({
    required int length,
    required bool includeLowercase,
    required bool includeUppercase,
    required bool includeNumbers,
    required bool includeSymbols,
  }) async {
    //requisicao
    final uri = Uri.parse('$_apiBase$_endpoint'); //end da api 
    //transforma o corpo da req. em json
    final body = json.encode({
      'length': length,
      'includeLowercase': includeLowercase,
      'includeUppercase': includeUppercase,
      'includeNumbers': includeNumbers,
      'includeSymbols': includeSymbols,
    });

  try {
      // Envia requisição POST para a API
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      // Verifica se a API respondeu com sucesso
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['password'] ?? 'Erro: resposta inválida da API';
      } else {
        // Caso a API responda com erro
        return 'Erro: API retornou status ${response.statusCode}';
      }
    } catch (e) {
      // Caso ocorra erro de conexão, tempo limite, etc.
      return 'Erro ao conectar à API: $e';
    }
  }
}

