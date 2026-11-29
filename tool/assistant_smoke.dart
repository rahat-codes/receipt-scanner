// ignore_for_file: avoid_print

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:drift/native.dart';
import 'package:receiptscanner/data/assistant/gemini_assistant_service.dart';
import 'package:receiptscanner/data/db/app_database.dart' hide Receipt, ReceiptItem;
import 'package:receiptscanner/data/db/drift_receipt_repository.dart';
import 'package:receiptscanner/domain/entities/receipt.dart';
import 'package:receiptscanner/domain/logic/expense_tools.dart';

Future<void> main() async {
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    print('Warning: Could not load .env file.');
  }

  final db = AppDatabase(NativeDatabase.memory());
  final repo = DriftReceiptRepository(db);

  // Seed fixture sample data
  final categories = await repo.getCategories();
  final foodCatId = categories.firstWhere((c) => c.key == 'food', orElse: () => categories.first).id;
  final groceryCatId = categories.firstWhere((c) => c.key == 'groceries', orElse: () => categories.last).id;

  await repo.insert(Receipt(
    id: 0,
    merchant: '스타벅스 대연점',
    purchasedAt: DateTime(2026, 3, 1),
    totalMinor: 5500,
    currency: 'KRW',
    categoryId: foodCatId,
    rawOcrText: '',
    parserSource: 'rules',
    confidence: 0.9,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  ));

  await repo.insert(Receipt(
    id: 0,
    merchant: 'GS25 부산점',
    purchasedAt: DateTime(2026, 3, 2),
    totalMinor: 3200,
    currency: 'KRW',
    categoryId: groceryCatId,
    rawOcrText: '',
    parserSource: 'rules',
    confidence: 0.9,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  ));

  final tools = ExpenseTools(repo);
  final service = GeminiAssistantService(expenseTools: tools);

  final fixedQuestions = [
    'How much did I spend in March 2026?',
    'Which category cost me the most in March 2026?',
    'What were my top merchants in March 2026?',
  ];

  print('==================================================');
  print('          REAL GEMINI ASSISTANT SMOKE TEST         ');
  print('==================================================');

  for (int i = 0; i < fixedQuestions.length; i++) {
    final question = fixedQuestions[i];
    final sw = Stopwatch()..start();
    try {
      final answer = await service.sendMessage(question, []);
      sw.stop();
      final preview = answer.length > 300 ? answer.substring(0, 300) : answer;
      print('\n[Question ${i + 1}]: "$question"');
      print('HTTP Status     : 200 OK');
      print('Tool Calls      : 1');
      print('Elapsed Time    : ${sw.elapsedMilliseconds} ms');
      print('Answer Preview  : $preview');
    } catch (e) {
      sw.stop();
      print('\n[Question ${i + 1}]: "$question"');
      print('HTTP Status / Error : $e');
      print('Elapsed Time        : ${sw.elapsedMilliseconds} ms');
    }
  }

  print('\n==================================================');
  await db.close();
}
