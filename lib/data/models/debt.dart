import 'package:isar/isar.dart';

part 'debt.g.dart';

@collection
class Debt {
  Id id = Isar.autoIncrement;

  late String customerName;
  late double amount;
  late String description;
  late DateTime dateCreated;
  DateTime? dateDue;
  bool isPaid = false;
  DateTime? datePaid;
}