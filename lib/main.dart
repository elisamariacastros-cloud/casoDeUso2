import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:sp_persistencia/controle/listaContatoController.dart';
import 'package:sp_persistencia/modelo/classes/contato.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Remove a faixa "DEBUG" do canto da tela
      debugShowCheckedModeBanner: false,

      title: 'Agenda de Contatos',

      // Configurações visual 
      theme: ThemeData(
        // muda a cor
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.pink,
        ),

        // Utiliza o padrão visual mais atual do Material Design
        useMaterial3: true,
      ),

      home: const AgendaPage(),
    );
  }
}

class AgendaPage extends StatefulWidget {
  const AgendaPage({super.key});

  @override
  State<AgendaPage> createState() => _AgendaPageState();
}

class _AgendaPageState extends State<AgendaPage> {

  // =========================
  // CONTROLADORES DOS CAMPOS
  

  // Controlam o texto digitado pelo usuário em cada campo
  final TextEditingController tecID = TextEditingController();
  final TextEditingController tecNome = TextEditingController();
  final TextEditingController tecTelefone = TextEditingController();
  final TextEditingController tecEmail = TextEditingController();

  // Lista que armazena os contatos exibidos na tela
  List<Contato> _contatos = [];

  // Indica se o formulário está no modo de edição
  bool editando = false;


  // =============
  // INICIALIZAÇÃO
  

  @override
  void initState() {
    super.initState();

    // Carrega os contatos salvos no dispositivo
    carregarDados();
  }


  // ===================
  // CARREGAR CONTATOS
  

  Future<void> carregarDados() async {

    // Busca os contatos através do Controller
    _contatos =
        await ListaContatoController.listarContatos();

    // Atualiza a tela
    setState(() {});
  }


  // ===============
  // LIMPAR CAMPOS
  

  void limparCampos() {

    // Limpa todos os campos do formulário
    tecID.clear();
    tecNome.clear();
    tecTelefone.clear();
    tecEmail.clear();

    // Volta o formulário para o modo de cadastro
    setState(() {
      editando = false;
    });
  }


  // ==============
  // SALVAR CONTATO
 

  Future<void> salvarContato() async {

    // Verifica se todos os campos foram preenchidos
    if (tecID.text.isEmpty ||
        tecNome.text.isEmpty ||
        tecTelefone.text.isEmpty ||
        tecEmail.text.isEmpty) {

      // Mostra uma mensagem para o usuário
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Preencha todos os campos!',
          ),
        ),
      );

      return;
    }

    // Converte os dados digitados para as variáveis
    int id = int.parse(tecID.text);
    String nome = tecNome.text;
    String telefone = tecTelefone.text;
    String email = tecEmail.text;

    // Verifica se o usuário está editando
    if (editando) {

      // Atualiza o contato existente
      await ListaContatoController.editarContato(
        id,
        nome,
        telefone,
        email,
      );

      // Mensagem de confirmação
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Contato atualizado com sucesso!',
          ),
        ),
      );

    } else {

  // Tenta cadastrar um novo contato
  bool cadastrado =
      await ListaContatoController.inserirContato(
    id,
    nome,
    telefone,
    email,
  );

  // Verifica se o ID já está cadastrado
  if (!cadastrado) {

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Já existe um contato com esse ID!',
        ),
      ),
    );

    return;
  }

  // Mensagem de confirmação
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text(
        'Contato adicionado com sucesso!',
      ),
    ),
  );
}

    // Atualiza a lista exibida na tela
    await carregarDados();

    // Limpa o formulário
    limparCampos();
  }


  // ================
  // PREPARAR EDIÇÃO
  

  void prepararEdicao(Contato contato) {

    // Coloca os dados do contato nos campos do formulário
    tecID.text = contato.id.toString();
    tecNome.text = contato.nome;
    tecTelefone.text = contato.telefone;
    tecEmail.text = contato.email;

    // Ativa o modo de edição
    setState(() {
      editando = true;
    });
  }


  // ===================
  // CONFIRMAR EXCLUSÃO
  

  Future<void> confirmarExclusao(
      Contato contato) async {

    // Abre uma caixa de diálogo para confirmar a exclusão
    final confirmar = await showDialog<bool>(
      context: context,

      builder: (context) {
        return AlertDialog(

          // Título da caixa de confirmação
          title: const Text(
            'Excluir contato?',
          ),

          // Mensagem exibida ao usuário
          content: Text(
            'Deseja realmente excluir ${contato.nome}?',
          ),

          actions: [

            // Botão para cancelar
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },

              child: const Text(
                'Cancelar',
              ),
            ),

            // Botão para confirmar
            FilledButton(
              onPressed: () {
                Navigator.pop(context, true);
              },

              child: const Text(
                'Excluir',
              ),
            ),
          ],
        );
      },
    );

    // Se o usuário confirmou a exclusão
    if (confirmar == true) {

      // Remove o contato através do Controller
      await ListaContatoController.deletarContato(
        contato.id,
      );

      // Atualiza a lista
      await carregarDados();

      // Mostra mensagem de confirmação
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Contato excluído!',
          ),
        ),
      );
    }
  }


  // ====================
  // CONSTRUÇÃO DA TELA
  
  @override
  Widget build(BuildContext context) {

    return Scaffold(

      // Cor de fundo da tela
      backgroundColor:
          Theme.of(context).colorScheme.surface,


      // ===============
      // BARRA SUPERIOR
      

      appBar: AppBar(

        // Ícone + título da agenda
        title: const Row(
          children: [

            // Ícone de contatos
            Icon(
              Icons.contacts_outlined,
            ),

            SizedBox(width: 10),

            // Nome do aplicativo
            Text(
              'Agenda Elisa e Aguillar',

              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),

        // Cor da barra superior
        backgroundColor:
            Theme.of(context)
                .colorScheme
                .inversePrimary,
      ),


      // ================
      // CORPO DA TELA
     
      body: SafeArea(

        child: Padding(
          padding: const EdgeInsets.all(16),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [

              // =================
              // TÍTULO DA PÁGINA
              

              const Text(
                'Seus contatos',

                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 4),

              // Texto explicativo
              Text(
                'Adicione e organize seus contatos',

                style: TextStyle(
                  color: Colors.grey.shade600,
                ),
              ),

              const SizedBox(height: 18),


              // ==========
              // FORMULÁRIO
              

              Card(
                // Elevação deixa o card visualmente destacado
                elevation: 2,

                child: Padding(
                  padding: const EdgeInsets.all(16),

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [

                      // Título do formulário
                      Row(
                        children: [

                          // Ícone muda de acordo com o modo
                          Icon(
                            editando
                                ? Icons.edit_outlined
                                : Icons.person_add_outlined,
                          ),

                          const SizedBox(width: 8),

                          Text(
                            editando
                                ? 'Editar contato'
                                : 'Novo contato',

                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),


                      // =========
                      // CAMPO ID
                      

                      TextField(
                        controller: tecID,

                        // Durante a edição o ID não pode ser alterado
                        enabled: !editando,

                        // Mostra teclado numérico
                        keyboardType:
                            TextInputType.number,

                        // Permite somente números
                        inputFormatters: [
                          FilteringTextInputFormatter
                              .digitsOnly,
                        ],

                        decoration:
                            const InputDecoration(

                          labelText: 'ID',

                          // Ícone do campo
                          prefixIcon:
                              Icon(Icons.tag),

                          // Borda do campo
                          border:
                              OutlineInputBorder(),
                        ),
                      ),

                      const SizedBox(height: 12),


                      // ============
                      // CAMPO NOME
                      

                      TextField(
                        controller: tecNome,

                        decoration:
                            const InputDecoration(

                          labelText: 'Nome',

                          prefixIcon:
                              Icon(
                            Icons.person_outline,
                          ),

                          border:
                              OutlineInputBorder(),
                        ),
                      ),

                      const SizedBox(height: 12),


                      // ==============
                      // CAMPO TELEFONE
                      

                      TextField(
                        controller: tecTelefone,

                        // Mostra teclado de telefone
                        keyboardType:
                            TextInputType.phone,

                        decoration:
                            const InputDecoration(

                          labelText: 'Telefone',

                          prefixIcon:
                              Icon(
                            Icons.phone_outlined,
                          ),

                          border:
                              OutlineInputBorder(),
                        ),
                      ),

                      const SizedBox(height: 12),


                      // ============
                      // CAMPO E-MAIL
                      

                      TextField(
                        controller: tecEmail,

                        // Mostra teclado adequado para e-mail
                        keyboardType:
                            TextInputType.emailAddress,

                        decoration:
                            const InputDecoration(

                          labelText: 'E-mail',

                          prefixIcon:
                              Icon(
                            Icons.email_outlined,
                          ),

                          border:
                              OutlineInputBorder(),
                        ),
                      ),

                      const SizedBox(height: 16),


                      // ====================
                      // BOTÕES DO FORMULÁRIO
                      

                      Row(
                        children: [

                          // Botão principal ocupa o espaço disponível
                          Expanded(
                            child:
                                FilledButton.icon(

                              // Chama a função de salvar
                              onPressed:
                                  salvarContato,

                              // Ícone muda entre adicionar e salvar
                              icon: Icon(
                                editando
                                    ? Icons.save_outlined
                                    : Icons.add,
                              ),

                              // Texto muda de acordo com o modo
                              label: Text(
                                editando
                                    ? 'Salvar alteração'
                                    : 'Adicionar contato',
                              ),
                            ),
                          ),

                          // Mostra cancelar somente durante a edição
                          if (editando) ...[

                            const SizedBox(width: 8),

                            // Botão cancelar
                            OutlinedButton(
                              onPressed:
                                  limparCampos,

                              child: const Text(
                                'Cancelar',
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),


              // ===============
              // TÍTULO DA LISTA
              

              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,

                children: [

                  const Text(
                    'Contatos cadastrados',

                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  // Mostra a quantidade de contatos
                  Text(
                    '${_contatos.length}',

                    style: TextStyle(
                      fontWeight: FontWeight.bold,

                      color:
                          Theme.of(context)
                              .colorScheme
                              .primary,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),


              // =================
              // LISTA DE CONTATOS
             

              Expanded(

                child: _contatos.isEmpty

                    // =================
                    // TELA SEM CONTATOS
                    

                    ? Center(
                        child: Column(
                          mainAxisAlignment:
                              MainAxisAlignment.center,

                          children: [

                            // Ícone exibido quando não há contatos
                            Icon(
                              Icons
                                  .person_search_outlined,

                              size: 70,

                              color:
                                  Colors.grey.shade400,
                            ),

                            const SizedBox(height: 12),

                            const Text(
                              'Nenhum contato ainda',

                              style: TextStyle(
                                fontSize: 18,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 4),

                            Text(
                              'Adicione seu primeiro contato acima.',

                              style: TextStyle(
                                color:
                                    Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      )


                    // =====================
                    // LISTAGEM DOS CONTATOS
                    

                    : ListView.builder(

                        // Quantidade de itens da lista
                        itemCount:
                            _contatos.length,

                        itemBuilder:
                            (context, index) {

                          // Pega o contato atual
                          final contato =
                              _contatos[index];

                          // Cada contato aparece dentro de um Card
                          return Card(

                            // Espaçamento entre os cards
                            margin:
                                const EdgeInsets.only(
                              bottom: 10,
                            ),

                            child: Padding(
                              padding:
                                  const EdgeInsets.all(8),

                              child: ListTile(

                                // ================
                                // ÍCONE DO CONTATO
                                

                                leading:
                                    CircleAvatar(
                                  radius: 26,

                                  // Mostra a primeira letra do nome
                                  child: Text(
                                    contato.nome
                                            .isNotEmpty
                                        ? contato.nome[0]
                                            .toUpperCase()
                                        : '?',

                                    style:
                                        const TextStyle(
                                      fontSize: 20,
                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  ),
                                ),


                                // ====
                                // NOME
                                

                                title: Text(
                                  contato.nome,

                                  style:
                                      const TextStyle(
                                    fontWeight:
                                        FontWeight.bold,

                                    fontSize: 17,
                                  ),
                                ),


                                // =================
                                // TELEFONE E E-MAIL
                                

                                subtitle: Padding(
                                  padding:
                                      const EdgeInsets
                                          .only(top: 4),

                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment
                                            .start,

                                    children: [

                                      // Telefone
                                      Row(
                                        children: [

                                          const Icon(
                                            Icons
                                                .phone_outlined,
                                            size: 16,
                                          ),

                                          const SizedBox(
                                              width: 5),

                                          Text(
                                            contato.telefone,
                                          ),
                                        ],
                                      ),

                                      const SizedBox(
                                          height: 3),

                                      // E-mail
                                      Row(
                                        children: [

                                          const Icon(
                                            Icons
                                                .email_outlined,
                                            size: 16,
                                          ),

                                          const SizedBox(
                                              width: 5),

                                          Expanded(
                                            child: Text(
                                              contato.email,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),

                                // Permite que o telefone e e-mail
                                // ocupem mais de uma linha
                                isThreeLine: true,


                                // =======================
                                // BOTÕES EDITAR E EXCLUIR
                                

                                trailing: Row(
                                  mainAxisSize:
                                      MainAxisSize.min,

                                  children: [

                                    // Botão editar
                                    IconButton(
                                      tooltip: 'Editar',

                                      icon:
                                          const Icon(
                                        Icons
                                            .edit_outlined,
                                      ),

                                      onPressed: () {
                                        prepararEdicao(
                                            contato);
                                      },
                                    ),

                                    // Botão excluir
                                    IconButton(
                                      tooltip: 'Excluir',

                                      icon:
                                          const Icon(
                                        Icons
                                            .delete_outline,
                                      ),

                                      onPressed: () {
                                        confirmarExclusao(
                                            contato);
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }


  // ========================
  // LIBERAR OS CONTROLADORES

  @override
  void dispose() {

    // Libera os recursos utilizados pelos campos
    tecID.dispose();
    tecNome.dispose();
    tecTelefone.dispose();
    tecEmail.dispose();

    super.dispose();
  }
}