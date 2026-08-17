import 'package:shared_preferences/shared_preferences.dart';
import 'package:sp_persistencia/modelo/classes/contato.dart';

class LocalStorageContatoService {
  // Chave utilizada para salvar os contatos
  static const String LISTA_CONTATOS = 'lista_contatos';

  // Salvar a lista de contatos
  static Future<void> salvarContatos(List<Contato> lista) async {
    final SharedPreferences prefs =
        await SharedPreferences.getInstance();

    // Converte a lista de contatos para uma String JSON
    final String encodedData = Contato.encode(lista);

    // Salva os dados no dispositivo
    await prefs.setString(LISTA_CONTATOS, encodedData);
  }

  // Recuperar a lista de contatos
  static Future<List<Contato>> carregarContatos() async {
    final SharedPreferences prefs =
        await SharedPreferences.getInstance();

    final String? contatosJson =
        prefs.getString(LISTA_CONTATOS);

    // Se não houver contatos salvos, retorna uma lista vazia
    if (contatosJson == null) {
      return [];
    }

    // Converte o JSON novamente para uma lista de Contato
    return Contato.decode(contatosJson);
  }
}