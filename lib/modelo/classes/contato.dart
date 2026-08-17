import 'dart:convert';

class Contato {
  final int id;
  final String nome;
  final String telefone;
  final String email;

  // Construtor da classe
  Contato({
    required this.id,
    required this.nome,
    required this.telefone,
    required this.email,
  });

  // Converte o objeto para um Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'telefone': telefone,
      'email': email,
    };
  }

  // Cria um objeto a partir de um Map
  factory Contato.fromMap(Map<String, dynamic> map) {
    return Contato(
      id: map['id'] ?? 0,
      nome: map['nome'] ?? '',
      telefone: map['telefone'] ?? '',
      email: map['email'] ?? '',
    );
  }

  // Converte uma lista de contatos para uma String JSON
  static String encode(List<Contato> contatos) => json.encode(
        contatos
            .map<Map<String, dynamic>>(
              (contato) => contato.toMap(),
            )
            .toList(),
      );

  // Converte uma String JSON para uma lista de contatos
  static List<Contato> decode(String contatosJson) =>
      (json.decode(contatosJson) as List<dynamic>)
          .map<Contato>(
            (item) => Contato.fromMap(item),
          )
          .toList();
}