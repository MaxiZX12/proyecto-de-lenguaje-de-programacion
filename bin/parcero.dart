/**
 * LENGUAJES DE PROGRAMACIÓN | 230-3254
 * SECCIÓN 0520 / 0590 - PROYECTO 1
 * * ESTUDIANTE:
 * - Nombre y Apellido: Maximiliano Fernandez
 * * DESCRIPCIÓN:
 * Motor del analizador sintáctico para el lenguaje formal LR (Lenguaje Recursivo).
 * Implementado mediante análisis por Descenso Recursivo bajo el paradigma OOP.
 */

// ==========================================
// 1. COMPONENTE LÉXICO: TOKENS Y LEXER para LR
// ==========================================

enum TokenType {
  // Palabras Clave (Keywords)
  fun, dev, ffun, caso, fcaso, sea, en,
  
  // Identificadores y Literales
  identifier, number,
  
  // Operadores
  plus, minus, multiply, divide, power,
  lessThan, greaterThan, lessEqual, greaterEqual, equal, arrow,
  
  // Signos de Puntuación y Delimitadores
  lParen, rParen, lBracket, rBracket, colon, semicolon, choiceSeparator,
  
  eof
}

class Token {
  final TokenType type;
  final String lexeme;
  final Object? literal;

  Token(this.type, this.lexeme, this.literal);

  @override
  String toString() => "Token(${type.name}, '$lexeme')";
}

class Lexer {
  final String source;
  final List<Token> _tokens = [];
  int _start = 0;
  int _current = 0;

  static const Map<String, TokenType> _keywords = {
    'fun': TokenType.fun,
    'dev': TokenType.dev,
    'ffun': TokenType.ffun,
    'caso': TokenType.caso,
    'fcaso': TokenType.fcaso,
    'sea': TokenType.sea,
    'en': TokenType.en,
  };

  Lexer(this.source);

  List<Token> tokenize() {
    while (!_isAtEnd()) {
      _start = _current;
      _scanToken();
    }
    _tokens.add(Token(TokenType.eof, "", null));
    return _tokens;
  }

  void _scanToken() {
    String c = _advance();
    switch (c) {
      case '(': _addToken(TokenType.lParen); break;
      case ')': _addToken(TokenType.rParen); break;
      case '[': _addToken(TokenType.lBracket); break;
      case ']':
        if (_peek() == '>') { _advance(); _addToken(TokenType.choiceSeparator); } // '[]'
        else { _addToken(TokenType.rBracket); }
        break;
      case ':': _addToken(TokenType.colon); break;
      case ';': _addToken(TokenType.semicolon); break;
      case '+': _addToken(TokenType.plus); break;
      case '-': 
        if (_peek() == '>') { _advance(); _addToken(TokenType.arrow); } // '->'
        else { _addToken(TokenType.minus); }
        break;
      case '*': _addToken(TokenType.multiply); break;
      case '/': _addToken(TokenType.divide); break;
      case '^': _addToken(TokenType.power); break;
      case '=': _addToken(TokenType.equal); break;
      case '<':
        if (_peek() == '=') { _advance(); _addToken(TokenType.lessEqual); }
        else { _addToken(TokenType.lessThan); }
        break;
      case '>':
        if (_peek() == '=') { _advance(); _addToken(TokenType.greaterEqual); }
        else { _addToken(TokenType.greaterThan); }
        break;
      case ' ':
      case '\r':
      case '\t':
      case '\n':
        break;
      default:
        if (_isDigit(c)) {
          _readNumber();
        } else if (_isAlpha(c)) {
          _readIdentifier();
        } else {
          throw Exception("Carácter no reconocido: '$c' en la posición $_current");
        }
        break;
    }
  }

  void _readNumber() {
    while (_isDigit(_peek())) _advance();
    if (_peek() == '.' && _isDigit(_peekNext())) {
      _advance(); // Consumir el '.'
      while (_isDigit(_peek())) _advance();
    }
    String value = source.substring(_start, _current);
    _addTokenWithLiteral(TokenType.number, double.parse(value));
  }

  void _readIdentifier() {
    while (_isAlphaNumeric(_peek())) _advance();
    String text = source.substring(_start, _current);
    TokenType type = _keywords[text] ?? TokenType.identifier;
    _addToken(type);
  }

  bool _isAtEnd() => _current >= source.length;
  String _advance() => source[_current++];
  String _peek() => _isAtEnd() ? '\x00' : source[_current];
  String _peekNext() => _current + 1 >= source.length ? '\x00' : source[_current + 1];

  bool _isDigit(String c) => c.isNotEmpty && c.codeUnitAt(0) >= 48 && c.codeUnitAt(0) <= 57;
  bool _isAlpha(String c) {
    if (c.isEmpty) return false;
    int code = c.codeUnitAt(0);
    return (code >= 65 && code <= 90) || (code >= 97 && code <= 122) || code == 95;
  }
  bool _isAlphaNumeric(String c) => _isAlpha(c) || _isDigit(c);

  void _addToken(TokenType type) => _addTokenWithLiteral(type, null);
  void _addTokenWithLiteral(TokenType type, Object? literal) {
    String text = source.substring(_start, _current);
    _tokens.add(Token(type, text, literal));
  }
}

// ==========================================
// 2. MODELO DEL ÁRBOL (AST NODES PARA LR)
// ==========================================

abstract class Expr {}

class BinaryExpr extends Expr {
  final Expr left;
  final Token operator;
  final Expr right;
  BinaryExpr(this.left, this.operator, this.right);
}

class NumberExpr extends Expr {
  final double value;
  NumberExpr(this.value);
}

class VariableExpr extends Expr {
  final Token name;
  VariableExpr(this.name);
}

class CallExpr extends Expr {
  final Token callee;
  final List<Expr> arguments;
  CallExpr(this.callee, this.arguments);
}

class CasoExpr extends Expr {
  final Expr condition;
  final List<MapEntry<Expr, Expr>> branches;
  CasoExpr(this.condition, this.branches);
}

class SeaExpr extends Expr {
  final Token id;
  final Expr value;
  final Expr body;
  SeaExpr(this.id, this.value, this.body);
}

abstract class Stmt {}

class ProgramStmt extends Stmt {
  final Token funcName;
  final List<MapEntry<Token, Token>> formParams;
  final List<MapEntry<Token, Token>> devParams;
  final Expr bodyExpression;

  ProgramStmt(this.funcName, this.formParams, this.devParams, this.bodyExpression);
}

// ==========================================
// 3. ANALIZADOR SINTÁCTICO (PARSER DE LR)
// ==========================================

class Parser {
  final List<Token> tokens;
  int _current = 0;

  Parser(this.tokens);

  List<Stmt> parse() {
    List<Stmt> statements = [];
    while (!_isAtEnd()) {
      statements.add(_prog());
    }
    return statements;
  }

  Stmt _prog() {
    _consume(TokenType.fun, "Se esperaba la palabra clave 'fun' al inicio del programa.");
    Token funcName = _consume(TokenType.identifier, "Se esperaba el identificador de la función.");
    
    _consume(TokenType.lParen, "Se esperaba '('.");
    List<MapEntry<Token, Token>> formParams = _parseParamForm();
    _consume(TokenType.rParen, "Se esperaba ')'.");
    
    _consume(TokenType.dev, "Se esperaba la palabra clave 'dev' de retorno.");
    
    _consume(TokenType.lParen, "Se esperaba '('.");
    List<MapEntry<Token, Token>> devParams = _parseParamForm();
    _consume(TokenType.rParen, "Se esperaba ')'.");
    
    _consume(TokenType.equal, "Se esperaba '=' antes de la expresión.");
    
    Expr body = _expression();
    
    _consume(TokenType.ffun, "Se esperaba 'ffun' al concluir la definición.");
    
    return ProgramStmt(funcName, formParams, devParams, body);
  }

  List<MapEntry<Token, Token>> _parseParamForm() {
    List<MapEntry<Token, Token>> params = [];
    if (_check(TokenType.identifier)) {
      do {
        Token id = _consume(TokenType.identifier, "Se esperaba identificador de parámetro.");
        _consume(TokenType.colon, "Se esperaba ':' para asignar tipo.");
        Token type = _consume(TokenType.identifier, "Se esperaba el tipo de dato.");
        params.add(MapEntry(id, type));
      } while (_match([TokenType.semicolon]));
    }
    return params;
  }

  Expr _expression() {
    if (_match([TokenType.caso])) return _parseCaso();
    if (_match([TokenType.sea])) return _parseSea();
    return _comparison();
  }

  Expr _parseCaso() {
    Expr condition = _expression();
    _consume(TokenType.arrow, "Se esperaba '->' en el bloque caso.");
    Expr firstResult = _expression();
    
    List<MapEntry<Expr, Expr>> branches = [MapEntry(condition, firstResult)];
    
    while (_match([TokenType.choiceSeparator])) {
      Expr nextCondition = _expression();
      _consume(TokenType.arrow, "Se esperaba '->' en la ramificación.");
      Expr nextResult = _expression();
      branches.add(MapEntry(nextCondition, nextResult));
    }
    
    _consume(TokenType.fcaso, "Se esperaba 'fcaso' para cerrar la condición.");
    return CasoExpr(condition, branches);
  }

  Expr _parseSea() {
    Token id = _consume(TokenType.identifier, "Se esperaba un identificador tras 'sea'.");
    _consume(TokenType.equal, "Se esperaba '='.");
    Expr value = _expression();
    _consume(TokenType.en, "Se esperaba la palabra clave 'en'.");
    Expr body = _expression();
    return SeaExpr(id, value, body);
  }

  Expr _comparison() {
    Expr expr = _term();
    if (_match([
      TokenType.lessThan, TokenType.greaterThan, 
      TokenType.lessEqual, TokenType.greaterEqual, TokenType.equal
    ])) {
      Token operator = _previous();
      Expr right = _term();
      expr = BinaryExpr(expr, operator, right);
    }
    return expr;
  }

  Expr _term() {
    Expr expr = _primary();
    while (_match([TokenType.plus, TokenType.minus, TokenType.multiply, TokenType.divide, TokenType.power])) {
      Token operator = _previous();
      Expr right = _primary();
      expr = BinaryExpr(expr, operator, right);
    }
    return expr;
  }

  Expr _primary() {
    if (_match([TokenType.number])) return NumberExpr(_previous().literal as double);

    if (_match([TokenType.identifier])) {
      Token name = _previous();
      if (_match([TokenType.lParen])) {
        List<Expr> arguments = [];
        if (!_check(TokenType.rParen)) {
          do {
            arguments.add(_expression());
          } while (_match([TokenType.comma]));
        }
        _consume(TokenType.rParen, "Se esperaba ')' tras los argumentos.");
        return CallExpr(name, arguments);
      }
      return VariableExpr(name);
    }

    throw Exception("Error sintáctico cerca del lexema: '${_peek().lexeme}'");
  }

  bool _match(List<TokenType> types) {
    for (TokenType type in types) {
      if (_check(type)) {
        _advance();
        return true;
      }
    }
    return false;
  }

  bool _check(TokenType type) {
    if (_isAtEnd()) return false;
    return _peek().type == type;
  }

  Token _advance() {
    if (!_isAtEnd()) _current++;
    return _previous();
  }

  bool _isAtEnd() => _peek().type == TokenType.eof;
  Token _peek() => tokens[_current];
  Token _previous() => tokens[_current - 1];

  Token _consume(TokenType type, String message) {
    if (_check(type)) return _advance();
    throw Exception("$message Encontrado: '${_peek().lexeme}'");
  }
}