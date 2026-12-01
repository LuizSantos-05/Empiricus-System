import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiException implements Exception {
  ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ApiService {
  ApiService({this.baseUrl = 'http://localhost:8080'});

  final String baseUrl;
  String? token;

  Map<String, String> get _headers {
    print('========== DEBUG API ==========');
    print('Token existe: ${token != null}');
    print('Token vazio: ${token?.isEmpty ?? true}');
    print('Authorization será enviado: ${token != null && token!.isNotEmpty}');
    print('================================');

    return {
      'Content-Type': 'application/json',
      if (token != null && token!.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<String> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/auth/login'),
      headers: _headers,
      body: jsonEncode({'email': email, 'password': password}),
    );
    final body = _decode(response);
    if (response.statusCode != 200) {
      throw ApiException(body['message']?.toString() ?? 'Falha no login.');
    }
    token = body['token'] as String;
    return token!;
  }

  Future<List<dynamic>> listarMesas(int restaurantId) =>
      _getList('/api/mesas?restaurantId=$restaurantId');

  Future<Map<String, dynamic>> criarMesa({
    required int restaurantId,
    required String tableNumber,
    required int capacidade,
  }) async {
    return _requestJson(
      http.post(
        Uri.parse('$baseUrl/api/mesas'),
        headers: _headers,
        body: jsonEncode({
          'restaurantId': restaurantId,
          'tableNumber': tableNumber,
          'capacidade': capacidade,
          'status': 'LIVRE',
        }),
      ),
    );
  }

  Future<Map<String, dynamic>> atualizarMesa({
    required int restaurantId,
    required int mesaId,
    String? tableNumber,
    int? capacidade,
    String? status,
  }) async {
    final body = <String, dynamic>{};
    if (tableNumber != null) body['tableNumber'] = tableNumber;
    if (capacidade != null) body['capacidade'] = capacidade;
    if (status != null) body['status'] = status;
    return _requestJson(
      http.put(
        Uri.parse('$baseUrl/api/mesas/$mesaId?restaurantId=$restaurantId'),
        headers: _headers,
        body: jsonEncode(body),
      ),
    );
  }

  Future<void> excluirMesa({
    required int restaurantId,
    required int mesaId,
  }) async {
    await _request(
      http.delete(
        Uri.parse('$baseUrl/api/mesas/$mesaId?restaurantId=$restaurantId'),
        headers: _headers,
      ),
    );
  }

  Future<List<dynamic>> listarFila(int restaurantId) =>
      _getList('/api/fila-espera?restaurantId=$restaurantId');

  Future<Map<String, dynamic>> adicionarFila({
    required int restaurantId,
    required String nome,
    required int pessoas,
    required String telefone,
    required String email,
  }) async {
    return _requestJson(
      http.post(
        Uri.parse('$baseUrl/api/fila-espera?restaurantId=$restaurantId'),
        headers: _headers,
        body: jsonEncode({
          'nome': nome,
          'quantidadePessoas': pessoas,
          'telefone': telefone,
          'email': email,
        }),
      ),
    );
  }

  Future<void> excluirFila({
    required int restaurantId,
    required int entradaId,
  }) async {
    await _request(
      http.delete(
        Uri.parse(
          '$baseUrl/api/fila-espera/$entradaId?restaurantId=$restaurantId',
        ),
        headers: _headers,
      ),
    );
  }

  Future<List<dynamic>> _getList(String path) async {
    print('DEBUG GET: $baseUrl$path');
    print('DEBUG HEADERS: ${_headers.keys.toList()}');
    final response = await http.get(
      Uri.parse('$baseUrl$path'),
      headers: _headers,
    );
    print('DEBUG STATUS: ${response.statusCode}');
    print('DEBUG RESPONSE URL: ${response.request?.url}');

    final body = _decode(response);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        body is Map
            ? body['message']?.toString() ?? 'Falha na requisicao.'
            : 'Falha na requisicao.',
      );
    }
    if (body is! List) {
      throw ApiException('Resposta invalida do servidor.');
    }
    return body;
  }

  Future<Map<String, dynamic>> _requestJson(
    Future<http.Response> future,
  ) async {
    final response = await future;
    final body = _decode(response);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        body is Map
            ? body['message']?.toString() ?? 'Falha na requisicao.'
            : 'Falha na requisicao.',
      );
    }
    if (body is! Map) {
      throw ApiException('Resposta invalida do servidor.');
    }
    return body.cast<String, dynamic>();
  }

  Future<void> _request(Future<http.Response> future) async {
    final response = await future;
    if (response.statusCode >= 200 && response.statusCode < 300) return;
    final body = _decode(response);
    throw ApiException(
      body is Map
          ? body['message']?.toString() ?? 'Falha na requisicao.'
          : 'Falha na requisicao.',
    );
  }

  dynamic _decode(http.Response response) {
    if (response.body.isEmpty) return null;
    return jsonDecode(utf8.decode(response.bodyBytes));
  }
}
