import 'package:sp_persistencia/modelo/classes/contato.dart';
import 'package:sp_persistencia/modelo/local_storage_contato_service.dart';

class ListaContatoController {

  // ============================================================
  // INSERIR CONTATO
  // ============================================================

  static Future<bool> inserirContato(
    int id,
    String nome,
    String telefone,
    String email,
  ) async {

    // Busca a lista que já está salva
    List<Contato> lista =
        await LocalStorageContatoService.carregarContatos();

    // Verifica se já existe um contato com esse ID
    bool idExiste =
        lista.any((contato) => contato.id == id);

    // Se o ID já existir, não cadastra o contato
    if (idExiste) {
      return false;
    }

    // Adiciona o novo contato à lista
    lista.add(
      Contato(
        id: id,
        nome: nome,
        telefone: telefone,
        email: email,
      ),
    );

    // Salva a lista atualizada no dispositivo
    await LocalStorageContatoService.salvarContatos(lista);

    // Informa que o cadastro foi realizado
    return true;
  }


  // ============================================================
  // LISTAR CONTATOS
  // ============================================================

  static Future<List<Contato>> listarContatos() async {

    // Busca os contatos salvos no dispositivo
    return await LocalStorageContatoService.carregarContatos();
  }


  // ============================================================
  // EXCLUIR CONTATO
  // ============================================================

  static Future<void> deletarContato(int id) async {

    // Busca a lista atual
    List<Contato> lista =
        await LocalStorageContatoService.carregarContatos();

    // Remove o contato que possui o ID informado
    lista.removeWhere(
      (contato) => contato.id == id,
    );

    // Salva a lista atualizada
    await LocalStorageContatoService.salvarContatos(lista);
  }


  // ============================================================
  // EDITAR CONTATO
  // ============================================================

  static Future<void> editarContato(
    int id,
    String nome,
    String telefone,
    String email,
  ) async {

    // Busca a lista atual
    List<Contato> lista =
        await LocalStorageContatoService.carregarContatos();

    // Procura a posição do contato pelo ID
    int indice =
        lista.indexWhere(
      (contato) => contato.id == id,
    );

    // Se encontrou o contato
    if (indice != -1) {

      // Substitui o contato antigo pelo novo
      lista[indice] = Contato(
        id: id,
        nome: nome,
        telefone: telefone,
        email: email,
      );

      // Salva a lista atualizada
      await LocalStorageContatoService.salvarContatos(lista);
    }
  }


  // ============================================================
  // BUSCAR UM CONTATO
  // ============================================================

  static Future<Contato?> buscarContato(int id) async {

    // Busca a lista atual
    List<Contato> lista =
        await LocalStorageContatoService.carregarContatos();

    // Procura o contato pelo ID
    for (Contato contato in lista) {

      if (contato.id == id) {
        return contato;
      }
    }

    // Se não encontrou, retorna null
    return null;
  }
}