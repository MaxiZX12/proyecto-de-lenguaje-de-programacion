/**
 * LENGUAJES DE PROGRAMACIÓN | 230-3254
 * SECCIÓN 0520 / 0590 - PROYECTO 1
 * * ESTUDIANTE:
 * - Nombre y Apellido: Maximiliano Fernandez
 * * DESCRIPCIÓN:
 * Punto de entrada interactivo adaptado al Lenguaje Recursivo (LR) oficial.
 */

import 'dart:io';
import 'parcero.dart';

void main() {
  print("==================================================");
  print("      LR PARSER INTERACTIVO                     ");
  print("==================================================\n");
  print("Escribe tu especificación matemática en LR.");
  print("Ejemplo base estructurado:");
  print("fun mcd(a:int; b:int) dev(r:int) = caso a < b -> b [] a = b -> a fcaso ffun\n");
  
  stdout.write("Ingresa el código LR a analizar: ");
  String? codigoUsuario = stdin.readLineSync();

  if (codigoUsuario == null || codigoUsuario.trim().isEmpty) {
    // Si el usuario presiona Enter vacío, evaluamos un ejemplo nativo válido de LR
    codigoUsuario = "fun fib(n:entero) dev(r:entero) = caso n < 2 -> n [] n >= 2 -> fib(n-1) + fib(n-2) fcaso ffun";
    print("\n[!] Evaluando ejemplo por defecto de la sintaxis LR:");
  }

  print("\n--- ANALIZANDO CÓDIGO ---");
  print(codigoUsuario);
  print("------------------------\n");

  try {
    // 1. Analizador Léxico
    print("[1] Ejecutando Lexer (Extracción de componentes)...");
    Lexer lexer = Lexer(codigoUsuario);
    List<Token> tokens = lexer.tokenize();
    
    print("Fila de Tokens procesada:");
    for (var token in tokens) {
      print("  $token");
    }
    
    // 2. Analizador Sintáctico
    print("\n[2] Ejecutando Parser de Descenso Recursivo...");
    Parser parser = Parser(tokens);
    List<Stmt> ast = parser.parse();

    print("\n¡ESPECIFICACIÓN LR TOTALMENTE VÁLIDA! ");
    print("El parser procesó la estructura semántica y el AST de forma correcta.");

  } catch (e) {
    print("\n❌ FALLO DE ESPECIFICACIÓN EN LENGUAJE LR:");
    print(e);
  }
}