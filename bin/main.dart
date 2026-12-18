import 'dart:convert';
import 'dart:io';

import 'package:lab_dart/models/cocktail.dart';

const dataFile = 'data.json';

Future<List<Cocktail>> loadCocktails() async {
  final file = File(dataFile);
  if (!await file.exists()) return [];
  try {
    final raw = await file.readAsString();
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => Cocktail.fromJson(e as Map<String, dynamic>))
        .toList();
  } catch (e) {
    print('Не вдалося прочитати $dataFile ($e). Починаємо з порожнього списку.');
    return [];
  }
}

Future<void> saveCocktails(List<Cocktail> cocktails) async {
  try {
    final json = const JsonEncoder.withIndent('  ').convert(cocktails);
    await File(dataFile).writeAsString(json);
  } catch (e) {
    print('Не вдалося зберегти дані: $e');
  }
}

String prompt(String text) {
  stdout.write(text);
  return (stdin.readLineSync() ?? '').trim();
}

void printMenu() {
  print('\n=== Барна карта коктейлів ===');
  print('1. Показати список');
  print('2. Додати коктейль');
  print('3. Видалити коктейль');
  print('0. Вихід');
}

void showAll(List<Cocktail> cocktails) {
  if (cocktails.isEmpty) {
    print('Список порожній.');
    return;
  }
  for (final c in cocktails) {
    print(c);
  }
}

Future<void> addCocktail(List<Cocktail> cocktails) async {
  final name = prompt('Назва: ');
  if (name.isEmpty) {
    print('Назва не може бути порожньою.');
    return;
  }
  final category = prompt('Категорія (напр. Cocktail, Shot): ');
  final alc = prompt('Алкогольний? (y/n): ').toLowerCase();
  if (alc != 'y' && alc != 'n') {
    print('Потрібно ввести y або n.');
    return;
  }
  final nextId = cocktails.fold<int>(0, (m, c) => c.id > m ? c.id : m) + 1;
  cocktails.add(Cocktail(
    id: nextId,
    name: name,
    category: category.isEmpty ? 'Інше' : category,
    alcoholic: alc == 'y',
  ));
  await saveCocktails(cocktails);
  print('Додано.');
}

Future<void> deleteCocktail(List<Cocktail> cocktails) async {
  final id = int.tryParse(prompt('ID для видалення: '));
  if (id == null) {
    print('ID має бути числом.');
    return;
  }
  final before = cocktails.length;
  cocktails.removeWhere((c) => c.id == id);
  if (cocktails.length == before) {
    print('Коктейль з таким ID не знайдено.');
    return;
  }
  await saveCocktails(cocktails);
  print('Видалено.');
}

Future<void> main() async {
  final cocktails = await loadCocktails();

  while (true) {
    printMenu();
    switch (prompt('Оберіть пункт: ')) {
      case '1':
        showAll(cocktails);
      case '2':
        await addCocktail(cocktails);
      case '3':
        await deleteCocktail(cocktails);
      case '0':
        print('До побачення!');
        return;
      default:
        print('Невідомий пункт меню, спробуйте ще раз.');
    }
  }
}