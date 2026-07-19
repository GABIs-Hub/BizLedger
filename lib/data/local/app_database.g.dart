// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ProductsTable extends Products with TableInfo<$ProductsTable, Product>{
@override final GeneratedDatabase attachedDatabase;
final String? _alias;
$ProductsTable(this.attachedDatabase, [this._alias]);
static const VerificationMeta _idMeta = const VerificationMeta('id');
@override
late final GeneratedColumn<int> id = GeneratedColumn<int>('id', aliasedName, false, hasAutoIncrement: true, type: DriftSqlType.int, requiredDuringInsert: false, defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
static const VerificationMeta _nameMeta = const VerificationMeta('name');
@override
late final GeneratedColumn<String> name = GeneratedColumn<String>('name', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
static const VerificationMeta _priceMeta = const VerificationMeta('price');
@override
late final GeneratedColumn<double> price = GeneratedColumn<double>('price', aliasedName, false, type: DriftSqlType.double, requiredDuringInsert: true);
static const VerificationMeta _quantityMeta = const VerificationMeta('quantity');
@override
late final GeneratedColumn<int> quantity = GeneratedColumn<int>('quantity', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
static const VerificationMeta _categoryMeta = const VerificationMeta('category');
@override
late final GeneratedColumn<String> category = GeneratedColumn<String>('category', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant('General'));
static const VerificationMeta _thresholdMeta = const VerificationMeta('threshold');
@override
late final GeneratedColumn<int> threshold = GeneratedColumn<int>('threshold', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
static const VerificationMeta _isSyncedMeta = const VerificationMeta('isSynced');
@override
late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>('is_synced', aliasedName, false, type: DriftSqlType.bool, requiredDuringInsert: false, defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("is_synced" IN (0, 1))'), defaultValue: const Constant(false));
static const VerificationMeta _supabaseIdMeta = const VerificationMeta('supabaseId');
@override
late final GeneratedColumn<String> supabaseId = GeneratedColumn<String>('supabase_id', aliasedName, true, type: DriftSqlType.string, requiredDuringInsert: false);
@override
List<GeneratedColumn> get $columns => [id, name, price, quantity, category, threshold, isSynced, supabaseId];
@override
String get aliasedName => _alias ?? actualTableName;
@override
 String get actualTableName => $name;
static const String $name = 'products';
@override
VerificationContext validateIntegrity(Insertable<Product> instance, {bool isInserting = false}) {
final context = VerificationContext();
final data = instance.toColumns(true);
if (data.containsKey('id')) {
context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));}if (data.containsKey('name')) {
context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));} else if (isInserting) {
context.missing(_nameMeta);
}
if (data.containsKey('price')) {
context.handle(_priceMeta, price.isAcceptableOrUnknown(data['price']!, _priceMeta));} else if (isInserting) {
context.missing(_priceMeta);
}
if (data.containsKey('quantity')) {
context.handle(_quantityMeta, quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta));} else if (isInserting) {
context.missing(_quantityMeta);
}
if (data.containsKey('category')) {
context.handle(_categoryMeta, category.isAcceptableOrUnknown(data['category']!, _categoryMeta));}if (data.containsKey('threshold')) {
context.handle(_thresholdMeta, threshold.isAcceptableOrUnknown(data['threshold']!, _thresholdMeta));} else if (isInserting) {
context.missing(_thresholdMeta);
}
if (data.containsKey('is_synced')) {
context.handle(_isSyncedMeta, isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta));}if (data.containsKey('supabase_id')) {
context.handle(_supabaseIdMeta, supabaseId.isAcceptableOrUnknown(data['supabase_id']!, _supabaseIdMeta));}return context;
}
@override
Set<GeneratedColumn> get $primaryKey => {id};
@override Product map(Map<String, dynamic> data, {String? tablePrefix})  {
final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';return Product(id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!, name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!, price: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}price'])!, quantity: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}quantity'])!, category: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}category'])!, threshold: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}threshold'])!, isSynced: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}is_synced'])!, supabaseId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}supabase_id']), );
}
@override
$ProductsTable createAlias(String alias) {
return $ProductsTable(attachedDatabase, alias);}}class Product extends DataClass implements Insertable<Product> 
{
final int id;
final String name;
final double price;
final int quantity;
final String category;
final int threshold;
final bool isSynced;
final String? supabaseId;
const Product({required this.id, required this.name, required this.price, required this.quantity, required this.category, required this.threshold, required this.isSynced, this.supabaseId});@override
Map<String, Expression> toColumns(bool nullToAbsent) {
final map = <String, Expression> {};map['id'] = Variable<int>(id);
map['name'] = Variable<String>(name);
map['price'] = Variable<double>(price);
map['quantity'] = Variable<int>(quantity);
map['category'] = Variable<String>(category);
map['threshold'] = Variable<int>(threshold);
map['is_synced'] = Variable<bool>(isSynced);
if (!nullToAbsent || supabaseId != null){map['supabase_id'] = Variable<String>(supabaseId);
}return map; 
}
ProductsCompanion toCompanion(bool nullToAbsent) {
return ProductsCompanion(id: Value(id),name: Value(name),price: Value(price),quantity: Value(quantity),category: Value(category),threshold: Value(threshold),isSynced: Value(isSynced),supabaseId: supabaseId == null && nullToAbsent ? const Value.absent() : Value(supabaseId),);
}
factory Product.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
serializer ??= driftRuntimeOptions.defaultSerializer;
return Product(id: serializer.fromJson<int>(json['id']),name: serializer.fromJson<String>(json['name']),price: serializer.fromJson<double>(json['price']),quantity: serializer.fromJson<int>(json['quantity']),category: serializer.fromJson<String>(json['category']),threshold: serializer.fromJson<int>(json['threshold']),isSynced: serializer.fromJson<bool>(json['isSynced']),supabaseId: serializer.fromJson<String?>(json['supabaseId']),);}
@override Map<String, dynamic> toJson({ValueSerializer? serializer}) {
serializer ??= driftRuntimeOptions.defaultSerializer;
return <String, dynamic>{
'id': serializer.toJson<int>(id),'name': serializer.toJson<String>(name),'price': serializer.toJson<double>(price),'quantity': serializer.toJson<int>(quantity),'category': serializer.toJson<String>(category),'threshold': serializer.toJson<int>(threshold),'isSynced': serializer.toJson<bool>(isSynced),'supabaseId': serializer.toJson<String?>(supabaseId),};}Product copyWith({int? id,String? name,double? price,int? quantity,String? category,int? threshold,bool? isSynced,Value<String?> supabaseId = const Value.absent()}) => Product(id: id ?? this.id,name: name ?? this.name,price: price ?? this.price,quantity: quantity ?? this.quantity,category: category ?? this.category,threshold: threshold ?? this.threshold,isSynced: isSynced ?? this.isSynced,supabaseId: supabaseId.present ? supabaseId.value : this.supabaseId,);Product copyWithCompanion(ProductsCompanion data) {
return Product(
id: data.id.present ? data.id.value : this.id,name: data.name.present ? data.name.value : this.name,price: data.price.present ? data.price.value : this.price,quantity: data.quantity.present ? data.quantity.value : this.quantity,category: data.category.present ? data.category.value : this.category,threshold: data.threshold.present ? data.threshold.value : this.threshold,isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,supabaseId: data.supabaseId.present ? data.supabaseId.value : this.supabaseId,);
}
@override
String toString() {return (StringBuffer('Product(')..write('id: $id, ')..write('name: $name, ')..write('price: $price, ')..write('quantity: $quantity, ')..write('category: $category, ')..write('threshold: $threshold, ')..write('isSynced: $isSynced, ')..write('supabaseId: $supabaseId')..write(')')).toString();}
@override
 int get hashCode => Object.hash(id, name, price, quantity, category, threshold, isSynced, supabaseId);@override
bool operator ==(Object other) => identical(this, other) || (other is Product && other.id == this.id && other.name == this.name && other.price == this.price && other.quantity == this.quantity && other.category == this.category && other.threshold == this.threshold && other.isSynced == this.isSynced && other.supabaseId == this.supabaseId);
}class ProductsCompanion extends UpdateCompanion<Product> {
final Value<int> id;
final Value<String> name;
final Value<double> price;
final Value<int> quantity;
final Value<String> category;
final Value<int> threshold;
final Value<bool> isSynced;
final Value<String?> supabaseId;
const ProductsCompanion({this.id = const Value.absent(),this.name = const Value.absent(),this.price = const Value.absent(),this.quantity = const Value.absent(),this.category = const Value.absent(),this.threshold = const Value.absent(),this.isSynced = const Value.absent(),this.supabaseId = const Value.absent(),});
ProductsCompanion.insert({this.id = const Value.absent(),required String name,required double price,required int quantity,this.category = const Value.absent(),required int threshold,this.isSynced = const Value.absent(),this.supabaseId = const Value.absent(),}): name = Value(name), price = Value(price), quantity = Value(quantity), threshold = Value(threshold);
static Insertable<Product> custom({Expression<int>? id, 
Expression<String>? name, 
Expression<double>? price, 
Expression<int>? quantity, 
Expression<String>? category, 
Expression<int>? threshold, 
Expression<bool>? isSynced, 
Expression<String>? supabaseId, 
}) {
return RawValuesInsertable({if (id != null)'id': id,if (name != null)'name': name,if (price != null)'price': price,if (quantity != null)'quantity': quantity,if (category != null)'category': category,if (threshold != null)'threshold': threshold,if (isSynced != null)'is_synced': isSynced,if (supabaseId != null)'supabase_id': supabaseId,});
}ProductsCompanion copyWith({Value<int>? id, Value<String>? name, Value<double>? price, Value<int>? quantity, Value<String>? category, Value<int>? threshold, Value<bool>? isSynced, Value<String?>? supabaseId}) {
return ProductsCompanion(id: id ?? this.id,name: name ?? this.name,price: price ?? this.price,quantity: quantity ?? this.quantity,category: category ?? this.category,threshold: threshold ?? this.threshold,isSynced: isSynced ?? this.isSynced,supabaseId: supabaseId ?? this.supabaseId,);
}
@override
Map<String, Expression> toColumns(bool nullToAbsent) {
final map = <String, Expression> {};if (id.present) {
map['id'] = Variable<int>(id.value);}
if (name.present) {
map['name'] = Variable<String>(name.value);}
if (price.present) {
map['price'] = Variable<double>(price.value);}
if (quantity.present) {
map['quantity'] = Variable<int>(quantity.value);}
if (category.present) {
map['category'] = Variable<String>(category.value);}
if (threshold.present) {
map['threshold'] = Variable<int>(threshold.value);}
if (isSynced.present) {
map['is_synced'] = Variable<bool>(isSynced.value);}
if (supabaseId.present) {
map['supabase_id'] = Variable<String>(supabaseId.value);}
return map; 
}
@override
String toString() {return (StringBuffer('ProductsCompanion(')..write('id: $id, ')..write('name: $name, ')..write('price: $price, ')..write('quantity: $quantity, ')..write('category: $category, ')..write('threshold: $threshold, ')..write('isSynced: $isSynced, ')..write('supabaseId: $supabaseId')..write(')')).toString();}
}
class $SalesTable extends Sales with TableInfo<$SalesTable, Sale>{
@override final GeneratedDatabase attachedDatabase;
final String? _alias;
$SalesTable(this.attachedDatabase, [this._alias]);
static const VerificationMeta _idMeta = const VerificationMeta('id');
@override
late final GeneratedColumn<int> id = GeneratedColumn<int>('id', aliasedName, false, hasAutoIncrement: true, type: DriftSqlType.int, requiredDuringInsert: false, defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
static const VerificationMeta _dateMeta = const VerificationMeta('date');
@override
late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>('date', aliasedName, false, type: DriftSqlType.dateTime, requiredDuringInsert: false, defaultValue: currentDateAndTime);
static const VerificationMeta _totalMeta = const VerificationMeta('total');
@override
late final GeneratedColumn<double> total = GeneratedColumn<double>('total', aliasedName, false, type: DriftSqlType.double, requiredDuringInsert: true);
static const VerificationMeta _paymentTypeMeta = const VerificationMeta('paymentType');
@override
late final GeneratedColumn<String> paymentType = GeneratedColumn<String>('payment_type', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
static const VerificationMeta _customerNameMeta = const VerificationMeta('customerName');
@override
late final GeneratedColumn<String> customerName = GeneratedColumn<String>('customer_name', aliasedName, true, type: DriftSqlType.string, requiredDuringInsert: false);
static const VerificationMeta _isSyncedMeta = const VerificationMeta('isSynced');
@override
late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>('is_synced', aliasedName, false, type: DriftSqlType.bool, requiredDuringInsert: false, defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("is_synced" IN (0, 1))'), defaultValue: const Constant(false));
static const VerificationMeta _supabaseIdMeta = const VerificationMeta('supabaseId');
@override
late final GeneratedColumn<String> supabaseId = GeneratedColumn<String>('supabase_id', aliasedName, true, type: DriftSqlType.string, requiredDuringInsert: false);
@override
List<GeneratedColumn> get $columns => [id, date, total, paymentType, customerName, isSynced, supabaseId];
@override
String get aliasedName => _alias ?? actualTableName;
@override
 String get actualTableName => $name;
static const String $name = 'sales';
@override
VerificationContext validateIntegrity(Insertable<Sale> instance, {bool isInserting = false}) {
final context = VerificationContext();
final data = instance.toColumns(true);
if (data.containsKey('id')) {
context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));}if (data.containsKey('date')) {
context.handle(_dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));}if (data.containsKey('total')) {
context.handle(_totalMeta, total.isAcceptableOrUnknown(data['total']!, _totalMeta));} else if (isInserting) {
context.missing(_totalMeta);
}
if (data.containsKey('payment_type')) {
context.handle(_paymentTypeMeta, paymentType.isAcceptableOrUnknown(data['payment_type']!, _paymentTypeMeta));} else if (isInserting) {
context.missing(_paymentTypeMeta);
}
if (data.containsKey('customer_name')) {
context.handle(_customerNameMeta, customerName.isAcceptableOrUnknown(data['customer_name']!, _customerNameMeta));}if (data.containsKey('is_synced')) {
context.handle(_isSyncedMeta, isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta));}if (data.containsKey('supabase_id')) {
context.handle(_supabaseIdMeta, supabaseId.isAcceptableOrUnknown(data['supabase_id']!, _supabaseIdMeta));}return context;
}
@override
Set<GeneratedColumn> get $primaryKey => {id};
@override Sale map(Map<String, dynamic> data, {String? tablePrefix})  {
final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';return Sale(id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!, date: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}date'])!, total: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}total'])!, paymentType: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}payment_type'])!, customerName: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}customer_name']), isSynced: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}is_synced'])!, supabaseId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}supabase_id']), );
}
@override
$SalesTable createAlias(String alias) {
return $SalesTable(attachedDatabase, alias);}}class Sale extends DataClass implements Insertable<Sale> 
{
final int id;
final DateTime date;
final double total;
final String paymentType;
final String? customerName;
final bool isSynced;
final String? supabaseId;
const Sale({required this.id, required this.date, required this.total, required this.paymentType, this.customerName, required this.isSynced, this.supabaseId});@override
Map<String, Expression> toColumns(bool nullToAbsent) {
final map = <String, Expression> {};map['id'] = Variable<int>(id);
map['date'] = Variable<DateTime>(date);
map['total'] = Variable<double>(total);
map['payment_type'] = Variable<String>(paymentType);
if (!nullToAbsent || customerName != null){map['customer_name'] = Variable<String>(customerName);
}map['is_synced'] = Variable<bool>(isSynced);
if (!nullToAbsent || supabaseId != null){map['supabase_id'] = Variable<String>(supabaseId);
}return map; 
}
SalesCompanion toCompanion(bool nullToAbsent) {
return SalesCompanion(id: Value(id),date: Value(date),total: Value(total),paymentType: Value(paymentType),customerName: customerName == null && nullToAbsent ? const Value.absent() : Value(customerName),isSynced: Value(isSynced),supabaseId: supabaseId == null && nullToAbsent ? const Value.absent() : Value(supabaseId),);
}
factory Sale.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
serializer ??= driftRuntimeOptions.defaultSerializer;
return Sale(id: serializer.fromJson<int>(json['id']),date: serializer.fromJson<DateTime>(json['date']),total: serializer.fromJson<double>(json['total']),paymentType: serializer.fromJson<String>(json['paymentType']),customerName: serializer.fromJson<String?>(json['customerName']),isSynced: serializer.fromJson<bool>(json['isSynced']),supabaseId: serializer.fromJson<String?>(json['supabaseId']),);}
@override Map<String, dynamic> toJson({ValueSerializer? serializer}) {
serializer ??= driftRuntimeOptions.defaultSerializer;
return <String, dynamic>{
'id': serializer.toJson<int>(id),'date': serializer.toJson<DateTime>(date),'total': serializer.toJson<double>(total),'paymentType': serializer.toJson<String>(paymentType),'customerName': serializer.toJson<String?>(customerName),'isSynced': serializer.toJson<bool>(isSynced),'supabaseId': serializer.toJson<String?>(supabaseId),};}Sale copyWith({int? id,DateTime? date,double? total,String? paymentType,Value<String?> customerName = const Value.absent(),bool? isSynced,Value<String?> supabaseId = const Value.absent()}) => Sale(id: id ?? this.id,date: date ?? this.date,total: total ?? this.total,paymentType: paymentType ?? this.paymentType,customerName: customerName.present ? customerName.value : this.customerName,isSynced: isSynced ?? this.isSynced,supabaseId: supabaseId.present ? supabaseId.value : this.supabaseId,);Sale copyWithCompanion(SalesCompanion data) {
return Sale(
id: data.id.present ? data.id.value : this.id,date: data.date.present ? data.date.value : this.date,total: data.total.present ? data.total.value : this.total,paymentType: data.paymentType.present ? data.paymentType.value : this.paymentType,customerName: data.customerName.present ? data.customerName.value : this.customerName,isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,supabaseId: data.supabaseId.present ? data.supabaseId.value : this.supabaseId,);
}
@override
String toString() {return (StringBuffer('Sale(')..write('id: $id, ')..write('date: $date, ')..write('total: $total, ')..write('paymentType: $paymentType, ')..write('customerName: $customerName, ')..write('isSynced: $isSynced, ')..write('supabaseId: $supabaseId')..write(')')).toString();}
@override
 int get hashCode => Object.hash(id, date, total, paymentType, customerName, isSynced, supabaseId);@override
bool operator ==(Object other) => identical(this, other) || (other is Sale && other.id == this.id && other.date == this.date && other.total == this.total && other.paymentType == this.paymentType && other.customerName == this.customerName && other.isSynced == this.isSynced && other.supabaseId == this.supabaseId);
}class SalesCompanion extends UpdateCompanion<Sale> {
final Value<int> id;
final Value<DateTime> date;
final Value<double> total;
final Value<String> paymentType;
final Value<String?> customerName;
final Value<bool> isSynced;
final Value<String?> supabaseId;
const SalesCompanion({this.id = const Value.absent(),this.date = const Value.absent(),this.total = const Value.absent(),this.paymentType = const Value.absent(),this.customerName = const Value.absent(),this.isSynced = const Value.absent(),this.supabaseId = const Value.absent(),});
SalesCompanion.insert({this.id = const Value.absent(),this.date = const Value.absent(),required double total,required String paymentType,this.customerName = const Value.absent(),this.isSynced = const Value.absent(),this.supabaseId = const Value.absent(),}): total = Value(total), paymentType = Value(paymentType);
static Insertable<Sale> custom({Expression<int>? id, 
Expression<DateTime>? date, 
Expression<double>? total, 
Expression<String>? paymentType, 
Expression<String>? customerName, 
Expression<bool>? isSynced, 
Expression<String>? supabaseId, 
}) {
return RawValuesInsertable({if (id != null)'id': id,if (date != null)'date': date,if (total != null)'total': total,if (paymentType != null)'payment_type': paymentType,if (customerName != null)'customer_name': customerName,if (isSynced != null)'is_synced': isSynced,if (supabaseId != null)'supabase_id': supabaseId,});
}SalesCompanion copyWith({Value<int>? id, Value<DateTime>? date, Value<double>? total, Value<String>? paymentType, Value<String?>? customerName, Value<bool>? isSynced, Value<String?>? supabaseId}) {
return SalesCompanion(id: id ?? this.id,date: date ?? this.date,total: total ?? this.total,paymentType: paymentType ?? this.paymentType,customerName: customerName ?? this.customerName,isSynced: isSynced ?? this.isSynced,supabaseId: supabaseId ?? this.supabaseId,);
}
@override
Map<String, Expression> toColumns(bool nullToAbsent) {
final map = <String, Expression> {};if (id.present) {
map['id'] = Variable<int>(id.value);}
if (date.present) {
map['date'] = Variable<DateTime>(date.value);}
if (total.present) {
map['total'] = Variable<double>(total.value);}
if (paymentType.present) {
map['payment_type'] = Variable<String>(paymentType.value);}
if (customerName.present) {
map['customer_name'] = Variable<String>(customerName.value);}
if (isSynced.present) {
map['is_synced'] = Variable<bool>(isSynced.value);}
if (supabaseId.present) {
map['supabase_id'] = Variable<String>(supabaseId.value);}
return map; 
}
@override
String toString() {return (StringBuffer('SalesCompanion(')..write('id: $id, ')..write('date: $date, ')..write('total: $total, ')..write('paymentType: $paymentType, ')..write('customerName: $customerName, ')..write('isSynced: $isSynced, ')..write('supabaseId: $supabaseId')..write(')')).toString();}
}
class $SaleItemsTable extends SaleItems with TableInfo<$SaleItemsTable, SaleItem>{
@override final GeneratedDatabase attachedDatabase;
final String? _alias;
$SaleItemsTable(this.attachedDatabase, [this._alias]);
static const VerificationMeta _idMeta = const VerificationMeta('id');
@override
late final GeneratedColumn<int> id = GeneratedColumn<int>('id', aliasedName, false, hasAutoIncrement: true, type: DriftSqlType.int, requiredDuringInsert: false, defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
static const VerificationMeta _saleIdMeta = const VerificationMeta('saleId');
@override
late final GeneratedColumn<int> saleId = GeneratedColumn<int>('sale_id', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true, defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES sales (id)'));
static const VerificationMeta _productIdMeta = const VerificationMeta('productId');
@override
late final GeneratedColumn<int> productId = GeneratedColumn<int>('product_id', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
static const VerificationMeta _productNameMeta = const VerificationMeta('productName');
@override
late final GeneratedColumn<String> productName = GeneratedColumn<String>('product_name', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
static const VerificationMeta _quantityMeta = const VerificationMeta('quantity');
@override
late final GeneratedColumn<int> quantity = GeneratedColumn<int>('quantity', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
static const VerificationMeta _priceMeta = const VerificationMeta('price');
@override
late final GeneratedColumn<double> price = GeneratedColumn<double>('price', aliasedName, false, type: DriftSqlType.double, requiredDuringInsert: true);
@override
List<GeneratedColumn> get $columns => [id, saleId, productId, productName, quantity, price];
@override
String get aliasedName => _alias ?? actualTableName;
@override
 String get actualTableName => $name;
static const String $name = 'sale_items';
@override
VerificationContext validateIntegrity(Insertable<SaleItem> instance, {bool isInserting = false}) {
final context = VerificationContext();
final data = instance.toColumns(true);
if (data.containsKey('id')) {
context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));}if (data.containsKey('sale_id')) {
context.handle(_saleIdMeta, saleId.isAcceptableOrUnknown(data['sale_id']!, _saleIdMeta));} else if (isInserting) {
context.missing(_saleIdMeta);
}
if (data.containsKey('product_id')) {
context.handle(_productIdMeta, productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta));} else if (isInserting) {
context.missing(_productIdMeta);
}
if (data.containsKey('product_name')) {
context.handle(_productNameMeta, productName.isAcceptableOrUnknown(data['product_name']!, _productNameMeta));} else if (isInserting) {
context.missing(_productNameMeta);
}
if (data.containsKey('quantity')) {
context.handle(_quantityMeta, quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta));} else if (isInserting) {
context.missing(_quantityMeta);
}
if (data.containsKey('price')) {
context.handle(_priceMeta, price.isAcceptableOrUnknown(data['price']!, _priceMeta));} else if (isInserting) {
context.missing(_priceMeta);
}
return context;
}
@override
Set<GeneratedColumn> get $primaryKey => {id};
@override SaleItem map(Map<String, dynamic> data, {String? tablePrefix})  {
final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';return SaleItem(id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!, saleId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}sale_id'])!, productId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}product_id'])!, productName: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}product_name'])!, quantity: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}quantity'])!, price: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}price'])!, );
}
@override
$SaleItemsTable createAlias(String alias) {
return $SaleItemsTable(attachedDatabase, alias);}}class SaleItem extends DataClass implements Insertable<SaleItem> 
{
final int id;
final int saleId;
final int productId;
final String productName;
final int quantity;
final double price;
const SaleItem({required this.id, required this.saleId, required this.productId, required this.productName, required this.quantity, required this.price});@override
Map<String, Expression> toColumns(bool nullToAbsent) {
final map = <String, Expression> {};map['id'] = Variable<int>(id);
map['sale_id'] = Variable<int>(saleId);
map['product_id'] = Variable<int>(productId);
map['product_name'] = Variable<String>(productName);
map['quantity'] = Variable<int>(quantity);
map['price'] = Variable<double>(price);
return map; 
}
SaleItemsCompanion toCompanion(bool nullToAbsent) {
return SaleItemsCompanion(id: Value(id),saleId: Value(saleId),productId: Value(productId),productName: Value(productName),quantity: Value(quantity),price: Value(price),);
}
factory SaleItem.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
serializer ??= driftRuntimeOptions.defaultSerializer;
return SaleItem(id: serializer.fromJson<int>(json['id']),saleId: serializer.fromJson<int>(json['saleId']),productId: serializer.fromJson<int>(json['productId']),productName: serializer.fromJson<String>(json['productName']),quantity: serializer.fromJson<int>(json['quantity']),price: serializer.fromJson<double>(json['price']),);}
@override Map<String, dynamic> toJson({ValueSerializer? serializer}) {
serializer ??= driftRuntimeOptions.defaultSerializer;
return <String, dynamic>{
'id': serializer.toJson<int>(id),'saleId': serializer.toJson<int>(saleId),'productId': serializer.toJson<int>(productId),'productName': serializer.toJson<String>(productName),'quantity': serializer.toJson<int>(quantity),'price': serializer.toJson<double>(price),};}SaleItem copyWith({int? id,int? saleId,int? productId,String? productName,int? quantity,double? price}) => SaleItem(id: id ?? this.id,saleId: saleId ?? this.saleId,productId: productId ?? this.productId,productName: productName ?? this.productName,quantity: quantity ?? this.quantity,price: price ?? this.price,);SaleItem copyWithCompanion(SaleItemsCompanion data) {
return SaleItem(
id: data.id.present ? data.id.value : this.id,saleId: data.saleId.present ? data.saleId.value : this.saleId,productId: data.productId.present ? data.productId.value : this.productId,productName: data.productName.present ? data.productName.value : this.productName,quantity: data.quantity.present ? data.quantity.value : this.quantity,price: data.price.present ? data.price.value : this.price,);
}
@override
String toString() {return (StringBuffer('SaleItem(')..write('id: $id, ')..write('saleId: $saleId, ')..write('productId: $productId, ')..write('productName: $productName, ')..write('quantity: $quantity, ')..write('price: $price')..write(')')).toString();}
@override
 int get hashCode => Object.hash(id, saleId, productId, productName, quantity, price);@override
bool operator ==(Object other) => identical(this, other) || (other is SaleItem && other.id == this.id && other.saleId == this.saleId && other.productId == this.productId && other.productName == this.productName && other.quantity == this.quantity && other.price == this.price);
}class SaleItemsCompanion extends UpdateCompanion<SaleItem> {
final Value<int> id;
final Value<int> saleId;
final Value<int> productId;
final Value<String> productName;
final Value<int> quantity;
final Value<double> price;
const SaleItemsCompanion({this.id = const Value.absent(),this.saleId = const Value.absent(),this.productId = const Value.absent(),this.productName = const Value.absent(),this.quantity = const Value.absent(),this.price = const Value.absent(),});
SaleItemsCompanion.insert({this.id = const Value.absent(),required int saleId,required int productId,required String productName,required int quantity,required double price,}): saleId = Value(saleId), productId = Value(productId), productName = Value(productName), quantity = Value(quantity), price = Value(price);
static Insertable<SaleItem> custom({Expression<int>? id, 
Expression<int>? saleId, 
Expression<int>? productId, 
Expression<String>? productName, 
Expression<int>? quantity, 
Expression<double>? price, 
}) {
return RawValuesInsertable({if (id != null)'id': id,if (saleId != null)'sale_id': saleId,if (productId != null)'product_id': productId,if (productName != null)'product_name': productName,if (quantity != null)'quantity': quantity,if (price != null)'price': price,});
}SaleItemsCompanion copyWith({Value<int>? id, Value<int>? saleId, Value<int>? productId, Value<String>? productName, Value<int>? quantity, Value<double>? price}) {
return SaleItemsCompanion(id: id ?? this.id,saleId: saleId ?? this.saleId,productId: productId ?? this.productId,productName: productName ?? this.productName,quantity: quantity ?? this.quantity,price: price ?? this.price,);
}
@override
Map<String, Expression> toColumns(bool nullToAbsent) {
final map = <String, Expression> {};if (id.present) {
map['id'] = Variable<int>(id.value);}
if (saleId.present) {
map['sale_id'] = Variable<int>(saleId.value);}
if (productId.present) {
map['product_id'] = Variable<int>(productId.value);}
if (productName.present) {
map['product_name'] = Variable<String>(productName.value);}
if (quantity.present) {
map['quantity'] = Variable<int>(quantity.value);}
if (price.present) {
map['price'] = Variable<double>(price.value);}
return map; 
}
@override
String toString() {return (StringBuffer('SaleItemsCompanion(')..write('id: $id, ')..write('saleId: $saleId, ')..write('productId: $productId, ')..write('productName: $productName, ')..write('quantity: $quantity, ')..write('price: $price')..write(')')).toString();}
}
class $ExpensesTable extends Expenses with TableInfo<$ExpensesTable, Expense>{
@override final GeneratedDatabase attachedDatabase;
final String? _alias;
$ExpensesTable(this.attachedDatabase, [this._alias]);
static const VerificationMeta _idMeta = const VerificationMeta('id');
@override
late final GeneratedColumn<int> id = GeneratedColumn<int>('id', aliasedName, false, hasAutoIncrement: true, type: DriftSqlType.int, requiredDuringInsert: false, defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
static const VerificationMeta _amountMeta = const VerificationMeta('amount');
@override
late final GeneratedColumn<double> amount = GeneratedColumn<double>('amount', aliasedName, false, type: DriftSqlType.double, requiredDuringInsert: true);
static const VerificationMeta _categoryMeta = const VerificationMeta('category');
@override
late final GeneratedColumn<String> category = GeneratedColumn<String>('category', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
static const VerificationMeta _descriptionMeta = const VerificationMeta('description');
@override
late final GeneratedColumn<String> description = GeneratedColumn<String>('description', aliasedName, true, type: DriftSqlType.string, requiredDuringInsert: false);
static const VerificationMeta _paymentMethodMeta = const VerificationMeta('paymentMethod');
@override
late final GeneratedColumn<String> paymentMethod = GeneratedColumn<String>('payment_method', aliasedName, true, type: DriftSqlType.string, requiredDuringInsert: false);
static const VerificationMeta _dateMeta = const VerificationMeta('date');
@override
late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>('date', aliasedName, false, type: DriftSqlType.dateTime, requiredDuringInsert: false, defaultValue: currentDateAndTime);
static const VerificationMeta _isSyncedMeta = const VerificationMeta('isSynced');
@override
late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>('is_synced', aliasedName, false, type: DriftSqlType.bool, requiredDuringInsert: false, defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("is_synced" IN (0, 1))'), defaultValue: const Constant(false));
static const VerificationMeta _supabaseIdMeta = const VerificationMeta('supabaseId');
@override
late final GeneratedColumn<String> supabaseId = GeneratedColumn<String>('supabase_id', aliasedName, true, type: DriftSqlType.string, requiredDuringInsert: false);
@override
List<GeneratedColumn> get $columns => [id, amount, category, description, paymentMethod, date, isSynced, supabaseId];
@override
String get aliasedName => _alias ?? actualTableName;
@override
 String get actualTableName => $name;
static const String $name = 'expenses';
@override
VerificationContext validateIntegrity(Insertable<Expense> instance, {bool isInserting = false}) {
final context = VerificationContext();
final data = instance.toColumns(true);
if (data.containsKey('id')) {
context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));}if (data.containsKey('amount')) {
context.handle(_amountMeta, amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));} else if (isInserting) {
context.missing(_amountMeta);
}
if (data.containsKey('category')) {
context.handle(_categoryMeta, category.isAcceptableOrUnknown(data['category']!, _categoryMeta));} else if (isInserting) {
context.missing(_categoryMeta);
}
if (data.containsKey('description')) {
context.handle(_descriptionMeta, description.isAcceptableOrUnknown(data['description']!, _descriptionMeta));}if (data.containsKey('payment_method')) {
context.handle(_paymentMethodMeta, paymentMethod.isAcceptableOrUnknown(data['payment_method']!, _paymentMethodMeta));}if (data.containsKey('date')) {
context.handle(_dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));}if (data.containsKey('is_synced')) {
context.handle(_isSyncedMeta, isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta));}if (data.containsKey('supabase_id')) {
context.handle(_supabaseIdMeta, supabaseId.isAcceptableOrUnknown(data['supabase_id']!, _supabaseIdMeta));}return context;
}
@override
Set<GeneratedColumn> get $primaryKey => {id};
@override Expense map(Map<String, dynamic> data, {String? tablePrefix})  {
final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';return Expense(id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!, amount: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}amount'])!, category: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}category'])!, description: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}description']), paymentMethod: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}payment_method']), date: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}date'])!, isSynced: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}is_synced'])!, supabaseId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}supabase_id']), );
}
@override
$ExpensesTable createAlias(String alias) {
return $ExpensesTable(attachedDatabase, alias);}}class Expense extends DataClass implements Insertable<Expense> 
{
final int id;
final double amount;
final String category;
final String? description;
final String? paymentMethod;
final DateTime date;
final bool isSynced;
final String? supabaseId;
const Expense({required this.id, required this.amount, required this.category, this.description, this.paymentMethod, required this.date, required this.isSynced, this.supabaseId});@override
Map<String, Expression> toColumns(bool nullToAbsent) {
final map = <String, Expression> {};map['id'] = Variable<int>(id);
map['amount'] = Variable<double>(amount);
map['category'] = Variable<String>(category);
if (!nullToAbsent || description != null){map['description'] = Variable<String>(description);
}if (!nullToAbsent || paymentMethod != null){map['payment_method'] = Variable<String>(paymentMethod);
}map['date'] = Variable<DateTime>(date);
map['is_synced'] = Variable<bool>(isSynced);
if (!nullToAbsent || supabaseId != null){map['supabase_id'] = Variable<String>(supabaseId);
}return map; 
}
ExpensesCompanion toCompanion(bool nullToAbsent) {
return ExpensesCompanion(id: Value(id),amount: Value(amount),category: Value(category),description: description == null && nullToAbsent ? const Value.absent() : Value(description),paymentMethod: paymentMethod == null && nullToAbsent ? const Value.absent() : Value(paymentMethod),date: Value(date),isSynced: Value(isSynced),supabaseId: supabaseId == null && nullToAbsent ? const Value.absent() : Value(supabaseId),);
}
factory Expense.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
serializer ??= driftRuntimeOptions.defaultSerializer;
return Expense(id: serializer.fromJson<int>(json['id']),amount: serializer.fromJson<double>(json['amount']),category: serializer.fromJson<String>(json['category']),description: serializer.fromJson<String?>(json['description']),paymentMethod: serializer.fromJson<String?>(json['paymentMethod']),date: serializer.fromJson<DateTime>(json['date']),isSynced: serializer.fromJson<bool>(json['isSynced']),supabaseId: serializer.fromJson<String?>(json['supabaseId']),);}
@override Map<String, dynamic> toJson({ValueSerializer? serializer}) {
serializer ??= driftRuntimeOptions.defaultSerializer;
return <String, dynamic>{
'id': serializer.toJson<int>(id),'amount': serializer.toJson<double>(amount),'category': serializer.toJson<String>(category),'description': serializer.toJson<String?>(description),'paymentMethod': serializer.toJson<String?>(paymentMethod),'date': serializer.toJson<DateTime>(date),'isSynced': serializer.toJson<bool>(isSynced),'supabaseId': serializer.toJson<String?>(supabaseId),};}Expense copyWith({int? id,double? amount,String? category,Value<String?> description = const Value.absent(),Value<String?> paymentMethod = const Value.absent(),DateTime? date,bool? isSynced,Value<String?> supabaseId = const Value.absent()}) => Expense(id: id ?? this.id,amount: amount ?? this.amount,category: category ?? this.category,description: description.present ? description.value : this.description,paymentMethod: paymentMethod.present ? paymentMethod.value : this.paymentMethod,date: date ?? this.date,isSynced: isSynced ?? this.isSynced,supabaseId: supabaseId.present ? supabaseId.value : this.supabaseId,);Expense copyWithCompanion(ExpensesCompanion data) {
return Expense(
id: data.id.present ? data.id.value : this.id,amount: data.amount.present ? data.amount.value : this.amount,category: data.category.present ? data.category.value : this.category,description: data.description.present ? data.description.value : this.description,paymentMethod: data.paymentMethod.present ? data.paymentMethod.value : this.paymentMethod,date: data.date.present ? data.date.value : this.date,isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,supabaseId: data.supabaseId.present ? data.supabaseId.value : this.supabaseId,);
}
@override
String toString() {return (StringBuffer('Expense(')..write('id: $id, ')..write('amount: $amount, ')..write('category: $category, ')..write('description: $description, ')..write('paymentMethod: $paymentMethod, ')..write('date: $date, ')..write('isSynced: $isSynced, ')..write('supabaseId: $supabaseId')..write(')')).toString();}
@override
 int get hashCode => Object.hash(id, amount, category, description, paymentMethod, date, isSynced, supabaseId);@override
bool operator ==(Object other) => identical(this, other) || (other is Expense && other.id == this.id && other.amount == this.amount && other.category == this.category && other.description == this.description && other.paymentMethod == this.paymentMethod && other.date == this.date && other.isSynced == this.isSynced && other.supabaseId == this.supabaseId);
}class ExpensesCompanion extends UpdateCompanion<Expense> {
final Value<int> id;
final Value<double> amount;
final Value<String> category;
final Value<String?> description;
final Value<String?> paymentMethod;
final Value<DateTime> date;
final Value<bool> isSynced;
final Value<String?> supabaseId;
const ExpensesCompanion({this.id = const Value.absent(),this.amount = const Value.absent(),this.category = const Value.absent(),this.description = const Value.absent(),this.paymentMethod = const Value.absent(),this.date = const Value.absent(),this.isSynced = const Value.absent(),this.supabaseId = const Value.absent(),});
ExpensesCompanion.insert({this.id = const Value.absent(),required double amount,required String category,this.description = const Value.absent(),this.paymentMethod = const Value.absent(),this.date = const Value.absent(),this.isSynced = const Value.absent(),this.supabaseId = const Value.absent(),}): amount = Value(amount), category = Value(category);
static Insertable<Expense> custom({Expression<int>? id, 
Expression<double>? amount, 
Expression<String>? category, 
Expression<String>? description, 
Expression<String>? paymentMethod, 
Expression<DateTime>? date, 
Expression<bool>? isSynced, 
Expression<String>? supabaseId, 
}) {
return RawValuesInsertable({if (id != null)'id': id,if (amount != null)'amount': amount,if (category != null)'category': category,if (description != null)'description': description,if (paymentMethod != null)'payment_method': paymentMethod,if (date != null)'date': date,if (isSynced != null)'is_synced': isSynced,if (supabaseId != null)'supabase_id': supabaseId,});
}ExpensesCompanion copyWith({Value<int>? id, Value<double>? amount, Value<String>? category, Value<String?>? description, Value<String?>? paymentMethod, Value<DateTime>? date, Value<bool>? isSynced, Value<String?>? supabaseId}) {
return ExpensesCompanion(id: id ?? this.id,amount: amount ?? this.amount,category: category ?? this.category,description: description ?? this.description,paymentMethod: paymentMethod ?? this.paymentMethod,date: date ?? this.date,isSynced: isSynced ?? this.isSynced,supabaseId: supabaseId ?? this.supabaseId,);
}
@override
Map<String, Expression> toColumns(bool nullToAbsent) {
final map = <String, Expression> {};if (id.present) {
map['id'] = Variable<int>(id.value);}
if (amount.present) {
map['amount'] = Variable<double>(amount.value);}
if (category.present) {
map['category'] = Variable<String>(category.value);}
if (description.present) {
map['description'] = Variable<String>(description.value);}
if (paymentMethod.present) {
map['payment_method'] = Variable<String>(paymentMethod.value);}
if (date.present) {
map['date'] = Variable<DateTime>(date.value);}
if (isSynced.present) {
map['is_synced'] = Variable<bool>(isSynced.value);}
if (supabaseId.present) {
map['supabase_id'] = Variable<String>(supabaseId.value);}
return map; 
}
@override
String toString() {return (StringBuffer('ExpensesCompanion(')..write('id: $id, ')..write('amount: $amount, ')..write('category: $category, ')..write('description: $description, ')..write('paymentMethod: $paymentMethod, ')..write('date: $date, ')..write('isSynced: $isSynced, ')..write('supabaseId: $supabaseId')..write(')')).toString();}
}
class $DebtsTable extends Debts with TableInfo<$DebtsTable, Debt>{
@override final GeneratedDatabase attachedDatabase;
final String? _alias;
$DebtsTable(this.attachedDatabase, [this._alias]);
static const VerificationMeta _idMeta = const VerificationMeta('id');
@override
late final GeneratedColumn<int> id = GeneratedColumn<int>('id', aliasedName, false, hasAutoIncrement: true, type: DriftSqlType.int, requiredDuringInsert: false, defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
static const VerificationMeta _customerNameMeta = const VerificationMeta('customerName');
@override
late final GeneratedColumn<String> customerName = GeneratedColumn<String>('customer_name', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
static const VerificationMeta _amountMeta = const VerificationMeta('amount');
@override
late final GeneratedColumn<double> amount = GeneratedColumn<double>('amount', aliasedName, false, type: DriftSqlType.double, requiredDuringInsert: true);
static const VerificationMeta _descriptionMeta = const VerificationMeta('description');
@override
late final GeneratedColumn<String> description = GeneratedColumn<String>('description', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
static const VerificationMeta _dateCreatedMeta = const VerificationMeta('dateCreated');
@override
late final GeneratedColumn<DateTime> dateCreated = GeneratedColumn<DateTime>('date_created', aliasedName, false, type: DriftSqlType.dateTime, requiredDuringInsert: false, defaultValue: currentDateAndTime);
static const VerificationMeta _dateDueMeta = const VerificationMeta('dateDue');
@override
late final GeneratedColumn<DateTime> dateDue = GeneratedColumn<DateTime>('date_due', aliasedName, true, type: DriftSqlType.dateTime, requiredDuringInsert: false);
static const VerificationMeta _isPaidMeta = const VerificationMeta('isPaid');
@override
late final GeneratedColumn<bool> isPaid = GeneratedColumn<bool>('is_paid', aliasedName, false, type: DriftSqlType.bool, requiredDuringInsert: false, defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("is_paid" IN (0, 1))'), defaultValue: const Constant(false));
static const VerificationMeta _datePaidMeta = const VerificationMeta('datePaid');
@override
late final GeneratedColumn<DateTime> datePaid = GeneratedColumn<DateTime>('date_paid', aliasedName, true, type: DriftSqlType.dateTime, requiredDuringInsert: false);
@override
List<GeneratedColumn> get $columns => [id, customerName, amount, description, dateCreated, dateDue, isPaid, datePaid];
@override
String get aliasedName => _alias ?? actualTableName;
@override
 String get actualTableName => $name;
static const String $name = 'debts';
@override
VerificationContext validateIntegrity(Insertable<Debt> instance, {bool isInserting = false}) {
final context = VerificationContext();
final data = instance.toColumns(true);
if (data.containsKey('id')) {
context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));}if (data.containsKey('customer_name')) {
context.handle(_customerNameMeta, customerName.isAcceptableOrUnknown(data['customer_name']!, _customerNameMeta));} else if (isInserting) {
context.missing(_customerNameMeta);
}
if (data.containsKey('amount')) {
context.handle(_amountMeta, amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));} else if (isInserting) {
context.missing(_amountMeta);
}
if (data.containsKey('description')) {
context.handle(_descriptionMeta, description.isAcceptableOrUnknown(data['description']!, _descriptionMeta));} else if (isInserting) {
context.missing(_descriptionMeta);
}
if (data.containsKey('date_created')) {
context.handle(_dateCreatedMeta, dateCreated.isAcceptableOrUnknown(data['date_created']!, _dateCreatedMeta));}if (data.containsKey('date_due')) {
context.handle(_dateDueMeta, dateDue.isAcceptableOrUnknown(data['date_due']!, _dateDueMeta));}if (data.containsKey('is_paid')) {
context.handle(_isPaidMeta, isPaid.isAcceptableOrUnknown(data['is_paid']!, _isPaidMeta));}if (data.containsKey('date_paid')) {
context.handle(_datePaidMeta, datePaid.isAcceptableOrUnknown(data['date_paid']!, _datePaidMeta));}return context;
}
@override
Set<GeneratedColumn> get $primaryKey => {id};
@override Debt map(Map<String, dynamic> data, {String? tablePrefix})  {
final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';return Debt(id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!, customerName: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}customer_name'])!, amount: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}amount'])!, description: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}description'])!, dateCreated: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}date_created'])!, dateDue: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}date_due']), isPaid: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}is_paid'])!, datePaid: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}date_paid']), );
}
@override
$DebtsTable createAlias(String alias) {
return $DebtsTable(attachedDatabase, alias);}}class Debt extends DataClass implements Insertable<Debt> 
{
final int id;
final String customerName;
final double amount;
final String description;
final DateTime dateCreated;
final DateTime? dateDue;
final bool isPaid;
final DateTime? datePaid;
const Debt({required this.id, required this.customerName, required this.amount, required this.description, required this.dateCreated, this.dateDue, required this.isPaid, this.datePaid});@override
Map<String, Expression> toColumns(bool nullToAbsent) {
final map = <String, Expression> {};map['id'] = Variable<int>(id);
map['customer_name'] = Variable<String>(customerName);
map['amount'] = Variable<double>(amount);
map['description'] = Variable<String>(description);
map['date_created'] = Variable<DateTime>(dateCreated);
if (!nullToAbsent || dateDue != null){map['date_due'] = Variable<DateTime>(dateDue);
}map['is_paid'] = Variable<bool>(isPaid);
if (!nullToAbsent || datePaid != null){map['date_paid'] = Variable<DateTime>(datePaid);
}return map; 
}
DebtsCompanion toCompanion(bool nullToAbsent) {
return DebtsCompanion(id: Value(id),customerName: Value(customerName),amount: Value(amount),description: Value(description),dateCreated: Value(dateCreated),dateDue: dateDue == null && nullToAbsent ? const Value.absent() : Value(dateDue),isPaid: Value(isPaid),datePaid: datePaid == null && nullToAbsent ? const Value.absent() : Value(datePaid),);
}
factory Debt.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
serializer ??= driftRuntimeOptions.defaultSerializer;
return Debt(id: serializer.fromJson<int>(json['id']),customerName: serializer.fromJson<String>(json['customerName']),amount: serializer.fromJson<double>(json['amount']),description: serializer.fromJson<String>(json['description']),dateCreated: serializer.fromJson<DateTime>(json['dateCreated']),dateDue: serializer.fromJson<DateTime?>(json['dateDue']),isPaid: serializer.fromJson<bool>(json['isPaid']),datePaid: serializer.fromJson<DateTime?>(json['datePaid']),);}
@override Map<String, dynamic> toJson({ValueSerializer? serializer}) {
serializer ??= driftRuntimeOptions.defaultSerializer;
return <String, dynamic>{
'id': serializer.toJson<int>(id),'customerName': serializer.toJson<String>(customerName),'amount': serializer.toJson<double>(amount),'description': serializer.toJson<String>(description),'dateCreated': serializer.toJson<DateTime>(dateCreated),'dateDue': serializer.toJson<DateTime?>(dateDue),'isPaid': serializer.toJson<bool>(isPaid),'datePaid': serializer.toJson<DateTime?>(datePaid),};}Debt copyWith({int? id,String? customerName,double? amount,String? description,DateTime? dateCreated,Value<DateTime?> dateDue = const Value.absent(),bool? isPaid,Value<DateTime?> datePaid = const Value.absent()}) => Debt(id: id ?? this.id,customerName: customerName ?? this.customerName,amount: amount ?? this.amount,description: description ?? this.description,dateCreated: dateCreated ?? this.dateCreated,dateDue: dateDue.present ? dateDue.value : this.dateDue,isPaid: isPaid ?? this.isPaid,datePaid: datePaid.present ? datePaid.value : this.datePaid,);Debt copyWithCompanion(DebtsCompanion data) {
return Debt(
id: data.id.present ? data.id.value : this.id,customerName: data.customerName.present ? data.customerName.value : this.customerName,amount: data.amount.present ? data.amount.value : this.amount,description: data.description.present ? data.description.value : this.description,dateCreated: data.dateCreated.present ? data.dateCreated.value : this.dateCreated,dateDue: data.dateDue.present ? data.dateDue.value : this.dateDue,isPaid: data.isPaid.present ? data.isPaid.value : this.isPaid,datePaid: data.datePaid.present ? data.datePaid.value : this.datePaid,);
}
@override
String toString() {return (StringBuffer('Debt(')..write('id: $id, ')..write('customerName: $customerName, ')..write('amount: $amount, ')..write('description: $description, ')..write('dateCreated: $dateCreated, ')..write('dateDue: $dateDue, ')..write('isPaid: $isPaid, ')..write('datePaid: $datePaid')..write(')')).toString();}
@override
 int get hashCode => Object.hash(id, customerName, amount, description, dateCreated, dateDue, isPaid, datePaid);@override
bool operator ==(Object other) => identical(this, other) || (other is Debt && other.id == this.id && other.customerName == this.customerName && other.amount == this.amount && other.description == this.description && other.dateCreated == this.dateCreated && other.dateDue == this.dateDue && other.isPaid == this.isPaid && other.datePaid == this.datePaid);
}class DebtsCompanion extends UpdateCompanion<Debt> {
final Value<int> id;
final Value<String> customerName;
final Value<double> amount;
final Value<String> description;
final Value<DateTime> dateCreated;
final Value<DateTime?> dateDue;
final Value<bool> isPaid;
final Value<DateTime?> datePaid;
const DebtsCompanion({this.id = const Value.absent(),this.customerName = const Value.absent(),this.amount = const Value.absent(),this.description = const Value.absent(),this.dateCreated = const Value.absent(),this.dateDue = const Value.absent(),this.isPaid = const Value.absent(),this.datePaid = const Value.absent(),});
DebtsCompanion.insert({this.id = const Value.absent(),required String customerName,required double amount,required String description,this.dateCreated = const Value.absent(),this.dateDue = const Value.absent(),this.isPaid = const Value.absent(),this.datePaid = const Value.absent(),}): customerName = Value(customerName), amount = Value(amount), description = Value(description);
static Insertable<Debt> custom({Expression<int>? id, 
Expression<String>? customerName, 
Expression<double>? amount, 
Expression<String>? description, 
Expression<DateTime>? dateCreated, 
Expression<DateTime>? dateDue, 
Expression<bool>? isPaid, 
Expression<DateTime>? datePaid, 
}) {
return RawValuesInsertable({if (id != null)'id': id,if (customerName != null)'customer_name': customerName,if (amount != null)'amount': amount,if (description != null)'description': description,if (dateCreated != null)'date_created': dateCreated,if (dateDue != null)'date_due': dateDue,if (isPaid != null)'is_paid': isPaid,if (datePaid != null)'date_paid': datePaid,});
}DebtsCompanion copyWith({Value<int>? id, Value<String>? customerName, Value<double>? amount, Value<String>? description, Value<DateTime>? dateCreated, Value<DateTime?>? dateDue, Value<bool>? isPaid, Value<DateTime?>? datePaid}) {
return DebtsCompanion(id: id ?? this.id,customerName: customerName ?? this.customerName,amount: amount ?? this.amount,description: description ?? this.description,dateCreated: dateCreated ?? this.dateCreated,dateDue: dateDue ?? this.dateDue,isPaid: isPaid ?? this.isPaid,datePaid: datePaid ?? this.datePaid,);
}
@override
Map<String, Expression> toColumns(bool nullToAbsent) {
final map = <String, Expression> {};if (id.present) {
map['id'] = Variable<int>(id.value);}
if (customerName.present) {
map['customer_name'] = Variable<String>(customerName.value);}
if (amount.present) {
map['amount'] = Variable<double>(amount.value);}
if (description.present) {
map['description'] = Variable<String>(description.value);}
if (dateCreated.present) {
map['date_created'] = Variable<DateTime>(dateCreated.value);}
if (dateDue.present) {
map['date_due'] = Variable<DateTime>(dateDue.value);}
if (isPaid.present) {
map['is_paid'] = Variable<bool>(isPaid.value);}
if (datePaid.present) {
map['date_paid'] = Variable<DateTime>(datePaid.value);}
return map; 
}
@override
String toString() {return (StringBuffer('DebtsCompanion(')..write('id: $id, ')..write('customerName: $customerName, ')..write('amount: $amount, ')..write('description: $description, ')..write('dateCreated: $dateCreated, ')..write('dateDue: $dateDue, ')..write('isPaid: $isPaid, ')..write('datePaid: $datePaid')..write(')')).toString();}
}
abstract class _$AppDatabase extends GeneratedDatabase{
_$AppDatabase(QueryExecutor e): super(e);
$AppDatabaseManager get managers => $AppDatabaseManager(this);
late final $ProductsTable products = $ProductsTable(this);
late final $SalesTable sales = $SalesTable(this);
late final $SaleItemsTable saleItems = $SaleItemsTable(this);
late final $ExpensesTable expenses = $ExpensesTable(this);
late final $DebtsTable debts = $DebtsTable(this);
@override
Iterable<TableInfo<Table, Object?>> get allTables => allSchemaEntities.whereType<TableInfo<Table, Object?>>();
@override
List<DatabaseSchemaEntity> get allSchemaEntities => [products, sales, saleItems, expenses, debts];
}
typedef $$ProductsTableCreateCompanionBuilder = ProductsCompanion Function({Value<int> id,required String name,required double price,required int quantity,Value<String> category,required int threshold,Value<bool> isSynced,Value<String?> supabaseId,});
typedef $$ProductsTableUpdateCompanionBuilder = ProductsCompanion Function({Value<int> id,Value<String> name,Value<double> price,Value<int> quantity,Value<String> category,Value<int> threshold,Value<bool> isSynced,Value<String?> supabaseId,});
class $$ProductsTableFilterComposer extends Composer<
        _$AppDatabase,
        $ProductsTable> {
        $$ProductsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
          ColumnFilters<int> get id => $composableBuilder(
      column: $table.id,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<String> get name => $composableBuilder(
      column: $table.name,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<double> get price => $composableBuilder(
      column: $table.price,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<int> get quantity => $composableBuilder(
      column: $table.quantity,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<String> get category => $composableBuilder(
      column: $table.category,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<int> get threshold => $composableBuilder(
      column: $table.threshold,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<bool> get isSynced => $composableBuilder(
      column: $table.isSynced,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<String> get supabaseId => $composableBuilder(
      column: $table.supabaseId,
      builder: (column) => 
      ColumnFilters(column));
      
        }
      class $$ProductsTableOrderingComposer extends Composer<
        _$AppDatabase,
        $ProductsTable> {
        $$ProductsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
          ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<double> get price => $composableBuilder(
      column: $table.price,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<int> get quantity => $composableBuilder(
      column: $table.quantity,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<String> get category => $composableBuilder(
      column: $table.category,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<int> get threshold => $composableBuilder(
      column: $table.threshold,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<bool> get isSynced => $composableBuilder(
      column: $table.isSynced,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<String> get supabaseId => $composableBuilder(
      column: $table.supabaseId,
      builder: (column) => 
      ColumnOrderings(column));
      
        }
      class $$ProductsTableAnnotationComposer extends Composer<
        _$AppDatabase,
        $ProductsTable> {
        $$ProductsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
          GeneratedColumn<int> get id => $composableBuilder(
      column: $table.id,
      builder: (column) => column);
      
GeneratedColumn<String> get name => $composableBuilder(
      column: $table.name,
      builder: (column) => column);
      
GeneratedColumn<double> get price => $composableBuilder(
      column: $table.price,
      builder: (column) => column);
      
GeneratedColumn<int> get quantity => $composableBuilder(
      column: $table.quantity,
      builder: (column) => column);
      
GeneratedColumn<String> get category => $composableBuilder(
      column: $table.category,
      builder: (column) => column);
      
GeneratedColumn<int> get threshold => $composableBuilder(
      column: $table.threshold,
      builder: (column) => column);
      
GeneratedColumn<bool> get isSynced => $composableBuilder(
      column: $table.isSynced,
      builder: (column) => column);
      
GeneratedColumn<String> get supabaseId => $composableBuilder(
      column: $table.supabaseId,
      builder: (column) => column);
      
        }
      class $$ProductsTableTableManager extends RootTableManager    <_$AppDatabase,
    $ProductsTable,
    Product,
    $$ProductsTableFilterComposer,
    $$ProductsTableOrderingComposer,
    $$ProductsTableAnnotationComposer,
    $$ProductsTableCreateCompanionBuilder,
    $$ProductsTableUpdateCompanionBuilder,
    (Product,BaseReferences<_$AppDatabase,$ProductsTable,Product>),
    Product,
    PrefetchHooks Function()
    > {
    $$ProductsTableTableManager(_$AppDatabase db, $ProductsTable table) : super(
      TableManagerState(
        db: db,
        table: table,
        createFilteringComposer: () => $$ProductsTableFilterComposer($db: db,$table:table),
        createOrderingComposer: () => $$ProductsTableOrderingComposer($db: db,$table:table),
        createComputedFieldComposer: () => $$ProductsTableAnnotationComposer($db: db,$table:table),
        updateCompanionCallback: ({Value<int> id = const Value.absent(),Value<String> name = const Value.absent(),Value<double> price = const Value.absent(),Value<int> quantity = const Value.absent(),Value<String> category = const Value.absent(),Value<int> threshold = const Value.absent(),Value<bool> isSynced = const Value.absent(),Value<String?> supabaseId = const Value.absent(),})=> ProductsCompanion(id: id,name: name,price: price,quantity: quantity,category: category,threshold: threshold,isSynced: isSynced,supabaseId: supabaseId,),
        createCompanionCallback: ({Value<int> id = const Value.absent(),required String name,required double price,required int quantity,Value<String> category = const Value.absent(),required int threshold,Value<bool> isSynced = const Value.absent(),Value<String?> supabaseId = const Value.absent(),})=> ProductsCompanion.insert(id: id,name: name,price: price,quantity: quantity,category: category,threshold: threshold,isSynced: isSynced,supabaseId: supabaseId,),
        withReferenceMapper: (p0) => p0
              .map(
                  (e) =>
                     (e.readTable(table), BaseReferences(db, table, e))
                  )
              .toList(),
        prefetchHooksCallback: null,
        ));
        }
    typedef $$ProductsTableProcessedTableManager = ProcessedTableManager    <_$AppDatabase,
    $ProductsTable,
    Product,
    $$ProductsTableFilterComposer,
    $$ProductsTableOrderingComposer,
    $$ProductsTableAnnotationComposer,
    $$ProductsTableCreateCompanionBuilder,
    $$ProductsTableUpdateCompanionBuilder,
    (Product,BaseReferences<_$AppDatabase,$ProductsTable,Product>),
    Product,
    PrefetchHooks Function()
    >;typedef $$SalesTableCreateCompanionBuilder = SalesCompanion Function({Value<int> id,Value<DateTime> date,required double total,required String paymentType,Value<String?> customerName,Value<bool> isSynced,Value<String?> supabaseId,});
typedef $$SalesTableUpdateCompanionBuilder = SalesCompanion Function({Value<int> id,Value<DateTime> date,Value<double> total,Value<String> paymentType,Value<String?> customerName,Value<bool> isSynced,Value<String?> supabaseId,});
      final class $$SalesTableReferences extends BaseReferences<
        _$AppDatabase,
        $SalesTable,
        Sale> {
        $$SalesTableReferences(super.$_db, super.$_table, super.$_typedResult);
        
                  
                  static MultiTypedResultKey<
          $SaleItemsTable,
          List<SaleItem>
        > _saleItemsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(
          db.saleItems, 
          aliasName: $_aliasNameGenerator(
            db.sales.id,
            db.saleItems.saleId)
        );

          $$SaleItemsTableProcessedTableManager get saleItemsRefs {
        final manager = $$SaleItemsTableTableManager(
            $_db, $_db.saleItems
            ).filter(
              (f) => f.saleId.id(
              $_item.id
            )
          );

          final cache = $_typedResult.readTableOrNull(_saleItemsRefsTable($_db));
          return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));


        }
        

      }class $$SalesTableFilterComposer extends Composer<
        _$AppDatabase,
        $SalesTable> {
        $$SalesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
          ColumnFilters<int> get id => $composableBuilder(
      column: $table.id,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<DateTime> get date => $composableBuilder(
      column: $table.date,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<double> get total => $composableBuilder(
      column: $table.total,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<String> get paymentType => $composableBuilder(
      column: $table.paymentType,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<String> get customerName => $composableBuilder(
      column: $table.customerName,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<bool> get isSynced => $composableBuilder(
      column: $table.isSynced,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<String> get supabaseId => $composableBuilder(
      column: $table.supabaseId,
      builder: (column) => 
      ColumnFilters(column));
      
        Expression<bool> saleItemsRefs(
          Expression<bool> Function( $$SaleItemsTableFilterComposer f) f
        ) {
                final $$SaleItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.saleItems,
      getReferencedColumn: (t) => t.saleId,
      builder: (joinBuilder,{$addJoinBuilderToRootComposer,$removeJoinBuilderFromRootComposer }) => 
      $$SaleItemsTableFilterComposer(
              $db: $db,
              $table: $db.saleItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
        ));
          return f(composer);
        }

        }
      class $$SalesTableOrderingComposer extends Composer<
        _$AppDatabase,
        $SalesTable> {
        $$SalesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
          ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<DateTime> get date => $composableBuilder(
      column: $table.date,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<double> get total => $composableBuilder(
      column: $table.total,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<String> get paymentType => $composableBuilder(
      column: $table.paymentType,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<String> get customerName => $composableBuilder(
      column: $table.customerName,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<bool> get isSynced => $composableBuilder(
      column: $table.isSynced,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<String> get supabaseId => $composableBuilder(
      column: $table.supabaseId,
      builder: (column) => 
      ColumnOrderings(column));
      
        }
      class $$SalesTableAnnotationComposer extends Composer<
        _$AppDatabase,
        $SalesTable> {
        $$SalesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
          GeneratedColumn<int> get id => $composableBuilder(
      column: $table.id,
      builder: (column) => column);
      
GeneratedColumn<DateTime> get date => $composableBuilder(
      column: $table.date,
      builder: (column) => column);
      
GeneratedColumn<double> get total => $composableBuilder(
      column: $table.total,
      builder: (column) => column);
      
GeneratedColumn<String> get paymentType => $composableBuilder(
      column: $table.paymentType,
      builder: (column) => column);
      
GeneratedColumn<String> get customerName => $composableBuilder(
      column: $table.customerName,
      builder: (column) => column);
      
GeneratedColumn<bool> get isSynced => $composableBuilder(
      column: $table.isSynced,
      builder: (column) => column);
      
GeneratedColumn<String> get supabaseId => $composableBuilder(
      column: $table.supabaseId,
      builder: (column) => column);
      
        Expression<T> saleItemsRefs<T extends Object>(
          Expression<T> Function( $$SaleItemsTableAnnotationComposer a) f
        ) {
                final $$SaleItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.saleItems,
      getReferencedColumn: (t) => t.saleId,
      builder: (joinBuilder,{$addJoinBuilderToRootComposer,$removeJoinBuilderFromRootComposer }) => 
      $$SaleItemsTableAnnotationComposer(
              $db: $db,
              $table: $db.saleItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
        ));
          return f(composer);
        }

        }
      class $$SalesTableTableManager extends RootTableManager    <_$AppDatabase,
    $SalesTable,
    Sale,
    $$SalesTableFilterComposer,
    $$SalesTableOrderingComposer,
    $$SalesTableAnnotationComposer,
    $$SalesTableCreateCompanionBuilder,
    $$SalesTableUpdateCompanionBuilder,
    (Sale,$$SalesTableReferences),
    Sale,
    PrefetchHooks Function({bool saleItemsRefs})
    > {
    $$SalesTableTableManager(_$AppDatabase db, $SalesTable table) : super(
      TableManagerState(
        db: db,
        table: table,
        createFilteringComposer: () => $$SalesTableFilterComposer($db: db,$table:table),
        createOrderingComposer: () => $$SalesTableOrderingComposer($db: db,$table:table),
        createComputedFieldComposer: () => $$SalesTableAnnotationComposer($db: db,$table:table),
        updateCompanionCallback: ({Value<int> id = const Value.absent(),Value<DateTime> date = const Value.absent(),Value<double> total = const Value.absent(),Value<String> paymentType = const Value.absent(),Value<String?> customerName = const Value.absent(),Value<bool> isSynced = const Value.absent(),Value<String?> supabaseId = const Value.absent(),})=> SalesCompanion(id: id,date: date,total: total,paymentType: paymentType,customerName: customerName,isSynced: isSynced,supabaseId: supabaseId,),
        createCompanionCallback: ({Value<int> id = const Value.absent(),Value<DateTime> date = const Value.absent(),required double total,required String paymentType,Value<String?> customerName = const Value.absent(),Value<bool> isSynced = const Value.absent(),Value<String?> supabaseId = const Value.absent(),})=> SalesCompanion.insert(id: id,date: date,total: total,paymentType: paymentType,customerName: customerName,isSynced: isSynced,supabaseId: supabaseId,),
        withReferenceMapper: (p0) => p0
              .map(
                  (e) =>
                     (e.readTable(table), $$SalesTableReferences(db, table, e))
                  )
              .toList(),
        prefetchHooksCallback:         ({saleItemsRefs = false}){
          return PrefetchHooks(
            db: db,
            explicitlyWatchedTables: [
             if (saleItemsRefs) db.saleItems
            ],
            addJoins: null,
            getPrefetchedDataCallback: (items) async {
            return [
                      if (saleItemsRefs) await $_getPrefetchedData(
                  currentTable: table,
                  referencedTable:
                      $$SalesTableReferences._saleItemsRefsTable(db),
                  managerFromTypedResult: (p0) =>
                      $$SalesTableReferences(db, table, p0).saleItemsRefs,
                  referencedItemsForCurrentItem: (item, referencedItems) =>
                      referencedItems.where((e) => e.saleId == item.id),
                  typedResults: items)
            
                ];
              },
          );
        }
,
        ));
        }
    typedef $$SalesTableProcessedTableManager = ProcessedTableManager    <_$AppDatabase,
    $SalesTable,
    Sale,
    $$SalesTableFilterComposer,
    $$SalesTableOrderingComposer,
    $$SalesTableAnnotationComposer,
    $$SalesTableCreateCompanionBuilder,
    $$SalesTableUpdateCompanionBuilder,
    (Sale,$$SalesTableReferences),
    Sale,
    PrefetchHooks Function({bool saleItemsRefs})
    >;typedef $$SaleItemsTableCreateCompanionBuilder = SaleItemsCompanion Function({Value<int> id,required int saleId,required int productId,required String productName,required int quantity,required double price,});
typedef $$SaleItemsTableUpdateCompanionBuilder = SaleItemsCompanion Function({Value<int> id,Value<int> saleId,Value<int> productId,Value<String> productName,Value<int> quantity,Value<double> price,});
      final class $$SaleItemsTableReferences extends BaseReferences<
        _$AppDatabase,
        $SaleItemsTable,
        SaleItem> {
        $$SaleItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);
        
                          static $SalesTable _saleIdTable(_$AppDatabase db) => 
            db.sales.createAlias($_aliasNameGenerator(
            db.saleItems.saleId,
            db.sales.id));
          

        $$SalesTableProcessedTableManager? get saleId {
          if ($_item.saleId == null) return null;
          final manager = $$SalesTableTableManager($_db, $_db.sales).filter((f) => f.id($_item.saleId!));
          final item = $_typedResult.readTableOrNull(_saleIdTable($_db));
          if (item == null) return manager;
          return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
        }


      }class $$SaleItemsTableFilterComposer extends Composer<
        _$AppDatabase,
        $SaleItemsTable> {
        $$SaleItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
          ColumnFilters<int> get id => $composableBuilder(
      column: $table.id,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<int> get productId => $composableBuilder(
      column: $table.productId,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<String> get productName => $composableBuilder(
      column: $table.productName,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<int> get quantity => $composableBuilder(
      column: $table.quantity,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<double> get price => $composableBuilder(
      column: $table.price,
      builder: (column) => 
      ColumnFilters(column));
      
        $$SalesTableFilterComposer get saleId {
                final $$SalesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleId,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder,{$addJoinBuilderToRootComposer,$removeJoinBuilderFromRootComposer }) => 
      $$SalesTableFilterComposer(
              $db: $db,
              $table: $db.sales,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
        ));
          return composer;
        }
        }
      class $$SaleItemsTableOrderingComposer extends Composer<
        _$AppDatabase,
        $SaleItemsTable> {
        $$SaleItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
          ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<int> get productId => $composableBuilder(
      column: $table.productId,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<String> get productName => $composableBuilder(
      column: $table.productName,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<int> get quantity => $composableBuilder(
      column: $table.quantity,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<double> get price => $composableBuilder(
      column: $table.price,
      builder: (column) => 
      ColumnOrderings(column));
      
        $$SalesTableOrderingComposer get saleId {
                final $$SalesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleId,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder,{$addJoinBuilderToRootComposer,$removeJoinBuilderFromRootComposer }) => 
      $$SalesTableOrderingComposer(
              $db: $db,
              $table: $db.sales,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
        ));
          return composer;
        }
        }
      class $$SaleItemsTableAnnotationComposer extends Composer<
        _$AppDatabase,
        $SaleItemsTable> {
        $$SaleItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
          GeneratedColumn<int> get id => $composableBuilder(
      column: $table.id,
      builder: (column) => column);
      
GeneratedColumn<int> get productId => $composableBuilder(
      column: $table.productId,
      builder: (column) => column);
      
GeneratedColumn<String> get productName => $composableBuilder(
      column: $table.productName,
      builder: (column) => column);
      
GeneratedColumn<int> get quantity => $composableBuilder(
      column: $table.quantity,
      builder: (column) => column);
      
GeneratedColumn<double> get price => $composableBuilder(
      column: $table.price,
      builder: (column) => column);
      
        $$SalesTableAnnotationComposer get saleId {
                final $$SalesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleId,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder,{$addJoinBuilderToRootComposer,$removeJoinBuilderFromRootComposer }) => 
      $$SalesTableAnnotationComposer(
              $db: $db,
              $table: $db.sales,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
        ));
          return composer;
        }
        }
      class $$SaleItemsTableTableManager extends RootTableManager    <_$AppDatabase,
    $SaleItemsTable,
    SaleItem,
    $$SaleItemsTableFilterComposer,
    $$SaleItemsTableOrderingComposer,
    $$SaleItemsTableAnnotationComposer,
    $$SaleItemsTableCreateCompanionBuilder,
    $$SaleItemsTableUpdateCompanionBuilder,
    (SaleItem,$$SaleItemsTableReferences),
    SaleItem,
    PrefetchHooks Function({bool saleId})
    > {
    $$SaleItemsTableTableManager(_$AppDatabase db, $SaleItemsTable table) : super(
      TableManagerState(
        db: db,
        table: table,
        createFilteringComposer: () => $$SaleItemsTableFilterComposer($db: db,$table:table),
        createOrderingComposer: () => $$SaleItemsTableOrderingComposer($db: db,$table:table),
        createComputedFieldComposer: () => $$SaleItemsTableAnnotationComposer($db: db,$table:table),
        updateCompanionCallback: ({Value<int> id = const Value.absent(),Value<int> saleId = const Value.absent(),Value<int> productId = const Value.absent(),Value<String> productName = const Value.absent(),Value<int> quantity = const Value.absent(),Value<double> price = const Value.absent(),})=> SaleItemsCompanion(id: id,saleId: saleId,productId: productId,productName: productName,quantity: quantity,price: price,),
        createCompanionCallback: ({Value<int> id = const Value.absent(),required int saleId,required int productId,required String productName,required int quantity,required double price,})=> SaleItemsCompanion.insert(id: id,saleId: saleId,productId: productId,productName: productName,quantity: quantity,price: price,),
        withReferenceMapper: (p0) => p0
              .map(
                  (e) =>
                     (e.readTable(table), $$SaleItemsTableReferences(db, table, e))
                  )
              .toList(),
        prefetchHooksCallback:         ({saleId = false}){
          return PrefetchHooks(
            db: db,
            explicitlyWatchedTables: [
             
            ],
            addJoins: <T extends TableManagerState<dynamic,dynamic,dynamic,dynamic,dynamic,dynamic,dynamic,dynamic,dynamic,dynamic,dynamic>>(state) {

                                  if (saleId){
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.saleId,
                    referencedTable:
                        $$SaleItemsTableReferences._saleIdTable(db),
                    referencedColumn:
                        $$SaleItemsTableReferences._saleIdTable(db).id,
                  ) as T;
               }

                return state;
              }
,
            getPrefetchedDataCallback: (items) async {
            return [
            
                ];
              },
          );
        }
,
        ));
        }
    typedef $$SaleItemsTableProcessedTableManager = ProcessedTableManager    <_$AppDatabase,
    $SaleItemsTable,
    SaleItem,
    $$SaleItemsTableFilterComposer,
    $$SaleItemsTableOrderingComposer,
    $$SaleItemsTableAnnotationComposer,
    $$SaleItemsTableCreateCompanionBuilder,
    $$SaleItemsTableUpdateCompanionBuilder,
    (SaleItem,$$SaleItemsTableReferences),
    SaleItem,
    PrefetchHooks Function({bool saleId})
    >;typedef $$ExpensesTableCreateCompanionBuilder = ExpensesCompanion Function({Value<int> id,required double amount,required String category,Value<String?> description,Value<String?> paymentMethod,Value<DateTime> date,Value<bool> isSynced,Value<String?> supabaseId,});
typedef $$ExpensesTableUpdateCompanionBuilder = ExpensesCompanion Function({Value<int> id,Value<double> amount,Value<String> category,Value<String?> description,Value<String?> paymentMethod,Value<DateTime> date,Value<bool> isSynced,Value<String?> supabaseId,});
class $$ExpensesTableFilterComposer extends Composer<
        _$AppDatabase,
        $ExpensesTable> {
        $$ExpensesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
          ColumnFilters<int> get id => $composableBuilder(
      column: $table.id,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<String> get category => $composableBuilder(
      column: $table.category,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<String> get description => $composableBuilder(
      column: $table.description,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<String> get paymentMethod => $composableBuilder(
      column: $table.paymentMethod,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<DateTime> get date => $composableBuilder(
      column: $table.date,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<bool> get isSynced => $composableBuilder(
      column: $table.isSynced,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<String> get supabaseId => $composableBuilder(
      column: $table.supabaseId,
      builder: (column) => 
      ColumnFilters(column));
      
        }
      class $$ExpensesTableOrderingComposer extends Composer<
        _$AppDatabase,
        $ExpensesTable> {
        $$ExpensesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
          ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<String> get category => $composableBuilder(
      column: $table.category,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<String> get description => $composableBuilder(
      column: $table.description,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<String> get paymentMethod => $composableBuilder(
      column: $table.paymentMethod,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<DateTime> get date => $composableBuilder(
      column: $table.date,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<bool> get isSynced => $composableBuilder(
      column: $table.isSynced,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<String> get supabaseId => $composableBuilder(
      column: $table.supabaseId,
      builder: (column) => 
      ColumnOrderings(column));
      
        }
      class $$ExpensesTableAnnotationComposer extends Composer<
        _$AppDatabase,
        $ExpensesTable> {
        $$ExpensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
          GeneratedColumn<int> get id => $composableBuilder(
      column: $table.id,
      builder: (column) => column);
      
GeneratedColumn<double> get amount => $composableBuilder(
      column: $table.amount,
      builder: (column) => column);
      
GeneratedColumn<String> get category => $composableBuilder(
      column: $table.category,
      builder: (column) => column);
      
GeneratedColumn<String> get description => $composableBuilder(
      column: $table.description,
      builder: (column) => column);
      
GeneratedColumn<String> get paymentMethod => $composableBuilder(
      column: $table.paymentMethod,
      builder: (column) => column);
      
GeneratedColumn<DateTime> get date => $composableBuilder(
      column: $table.date,
      builder: (column) => column);
      
GeneratedColumn<bool> get isSynced => $composableBuilder(
      column: $table.isSynced,
      builder: (column) => column);
      
GeneratedColumn<String> get supabaseId => $composableBuilder(
      column: $table.supabaseId,
      builder: (column) => column);
      
        }
      class $$ExpensesTableTableManager extends RootTableManager    <_$AppDatabase,
    $ExpensesTable,
    Expense,
    $$ExpensesTableFilterComposer,
    $$ExpensesTableOrderingComposer,
    $$ExpensesTableAnnotationComposer,
    $$ExpensesTableCreateCompanionBuilder,
    $$ExpensesTableUpdateCompanionBuilder,
    (Expense,BaseReferences<_$AppDatabase,$ExpensesTable,Expense>),
    Expense,
    PrefetchHooks Function()
    > {
    $$ExpensesTableTableManager(_$AppDatabase db, $ExpensesTable table) : super(
      TableManagerState(
        db: db,
        table: table,
        createFilteringComposer: () => $$ExpensesTableFilterComposer($db: db,$table:table),
        createOrderingComposer: () => $$ExpensesTableOrderingComposer($db: db,$table:table),
        createComputedFieldComposer: () => $$ExpensesTableAnnotationComposer($db: db,$table:table),
        updateCompanionCallback: ({Value<int> id = const Value.absent(),Value<double> amount = const Value.absent(),Value<String> category = const Value.absent(),Value<String?> description = const Value.absent(),Value<String?> paymentMethod = const Value.absent(),Value<DateTime> date = const Value.absent(),Value<bool> isSynced = const Value.absent(),Value<String?> supabaseId = const Value.absent(),})=> ExpensesCompanion(id: id,amount: amount,category: category,description: description,paymentMethod: paymentMethod,date: date,isSynced: isSynced,supabaseId: supabaseId,),
        createCompanionCallback: ({Value<int> id = const Value.absent(),required double amount,required String category,Value<String?> description = const Value.absent(),Value<String?> paymentMethod = const Value.absent(),Value<DateTime> date = const Value.absent(),Value<bool> isSynced = const Value.absent(),Value<String?> supabaseId = const Value.absent(),})=> ExpensesCompanion.insert(id: id,amount: amount,category: category,description: description,paymentMethod: paymentMethod,date: date,isSynced: isSynced,supabaseId: supabaseId,),
        withReferenceMapper: (p0) => p0
              .map(
                  (e) =>
                     (e.readTable(table), BaseReferences(db, table, e))
                  )
              .toList(),
        prefetchHooksCallback: null,
        ));
        }
    typedef $$ExpensesTableProcessedTableManager = ProcessedTableManager    <_$AppDatabase,
    $ExpensesTable,
    Expense,
    $$ExpensesTableFilterComposer,
    $$ExpensesTableOrderingComposer,
    $$ExpensesTableAnnotationComposer,
    $$ExpensesTableCreateCompanionBuilder,
    $$ExpensesTableUpdateCompanionBuilder,
    (Expense,BaseReferences<_$AppDatabase,$ExpensesTable,Expense>),
    Expense,
    PrefetchHooks Function()
    >;typedef $$DebtsTableCreateCompanionBuilder = DebtsCompanion Function({Value<int> id,required String customerName,required double amount,required String description,Value<DateTime> dateCreated,Value<DateTime?> dateDue,Value<bool> isPaid,Value<DateTime?> datePaid,});
typedef $$DebtsTableUpdateCompanionBuilder = DebtsCompanion Function({Value<int> id,Value<String> customerName,Value<double> amount,Value<String> description,Value<DateTime> dateCreated,Value<DateTime?> dateDue,Value<bool> isPaid,Value<DateTime?> datePaid,});
class $$DebtsTableFilterComposer extends Composer<
        _$AppDatabase,
        $DebtsTable> {
        $$DebtsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
          ColumnFilters<int> get id => $composableBuilder(
      column: $table.id,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<String> get customerName => $composableBuilder(
      column: $table.customerName,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<String> get description => $composableBuilder(
      column: $table.description,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<DateTime> get dateCreated => $composableBuilder(
      column: $table.dateCreated,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<DateTime> get dateDue => $composableBuilder(
      column: $table.dateDue,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<bool> get isPaid => $composableBuilder(
      column: $table.isPaid,
      builder: (column) => 
      ColumnFilters(column));
      
ColumnFilters<DateTime> get datePaid => $composableBuilder(
      column: $table.datePaid,
      builder: (column) => 
      ColumnFilters(column));
      
        }
      class $$DebtsTableOrderingComposer extends Composer<
        _$AppDatabase,
        $DebtsTable> {
        $$DebtsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
          ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<String> get customerName => $composableBuilder(
      column: $table.customerName,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<String> get description => $composableBuilder(
      column: $table.description,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<DateTime> get dateCreated => $composableBuilder(
      column: $table.dateCreated,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<DateTime> get dateDue => $composableBuilder(
      column: $table.dateDue,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<bool> get isPaid => $composableBuilder(
      column: $table.isPaid,
      builder: (column) => 
      ColumnOrderings(column));
      
ColumnOrderings<DateTime> get datePaid => $composableBuilder(
      column: $table.datePaid,
      builder: (column) => 
      ColumnOrderings(column));
      
        }
      class $$DebtsTableAnnotationComposer extends Composer<
        _$AppDatabase,
        $DebtsTable> {
        $$DebtsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
          GeneratedColumn<int> get id => $composableBuilder(
      column: $table.id,
      builder: (column) => column);
      
GeneratedColumn<String> get customerName => $composableBuilder(
      column: $table.customerName,
      builder: (column) => column);
      
GeneratedColumn<double> get amount => $composableBuilder(
      column: $table.amount,
      builder: (column) => column);
      
GeneratedColumn<String> get description => $composableBuilder(
      column: $table.description,
      builder: (column) => column);
      
GeneratedColumn<DateTime> get dateCreated => $composableBuilder(
      column: $table.dateCreated,
      builder: (column) => column);
      
GeneratedColumn<DateTime> get dateDue => $composableBuilder(
      column: $table.dateDue,
      builder: (column) => column);
      
GeneratedColumn<bool> get isPaid => $composableBuilder(
      column: $table.isPaid,
      builder: (column) => column);
      
GeneratedColumn<DateTime> get datePaid => $composableBuilder(
      column: $table.datePaid,
      builder: (column) => column);
      
        }
      class $$DebtsTableTableManager extends RootTableManager    <_$AppDatabase,
    $DebtsTable,
    Debt,
    $$DebtsTableFilterComposer,
    $$DebtsTableOrderingComposer,
    $$DebtsTableAnnotationComposer,
    $$DebtsTableCreateCompanionBuilder,
    $$DebtsTableUpdateCompanionBuilder,
    (Debt,BaseReferences<_$AppDatabase,$DebtsTable,Debt>),
    Debt,
    PrefetchHooks Function()
    > {
    $$DebtsTableTableManager(_$AppDatabase db, $DebtsTable table) : super(
      TableManagerState(
        db: db,
        table: table,
        createFilteringComposer: () => $$DebtsTableFilterComposer($db: db,$table:table),
        createOrderingComposer: () => $$DebtsTableOrderingComposer($db: db,$table:table),
        createComputedFieldComposer: () => $$DebtsTableAnnotationComposer($db: db,$table:table),
        updateCompanionCallback: ({Value<int> id = const Value.absent(),Value<String> customerName = const Value.absent(),Value<double> amount = const Value.absent(),Value<String> description = const Value.absent(),Value<DateTime> dateCreated = const Value.absent(),Value<DateTime?> dateDue = const Value.absent(),Value<bool> isPaid = const Value.absent(),Value<DateTime?> datePaid = const Value.absent(),})=> DebtsCompanion(id: id,customerName: customerName,amount: amount,description: description,dateCreated: dateCreated,dateDue: dateDue,isPaid: isPaid,datePaid: datePaid,),
        createCompanionCallback: ({Value<int> id = const Value.absent(),required String customerName,required double amount,required String description,Value<DateTime> dateCreated = const Value.absent(),Value<DateTime?> dateDue = const Value.absent(),Value<bool> isPaid = const Value.absent(),Value<DateTime?> datePaid = const Value.absent(),})=> DebtsCompanion.insert(id: id,customerName: customerName,amount: amount,description: description,dateCreated: dateCreated,dateDue: dateDue,isPaid: isPaid,datePaid: datePaid,),
        withReferenceMapper: (p0) => p0
              .map(
                  (e) =>
                     (e.readTable(table), BaseReferences(db, table, e))
                  )
              .toList(),
        prefetchHooksCallback: null,
        ));
        }
    typedef $$DebtsTableProcessedTableManager = ProcessedTableManager    <_$AppDatabase,
    $DebtsTable,
    Debt,
    $$DebtsTableFilterComposer,
    $$DebtsTableOrderingComposer,
    $$DebtsTableAnnotationComposer,
    $$DebtsTableCreateCompanionBuilder,
    $$DebtsTableUpdateCompanionBuilder,
    (Debt,BaseReferences<_$AppDatabase,$DebtsTable,Debt>),
    Debt,
    PrefetchHooks Function()
    >;class $AppDatabaseManager {
final _$AppDatabase _db;
$AppDatabaseManager(this._db);
$$ProductsTableTableManager get products => $$ProductsTableTableManager(_db, _db.products);
$$SalesTableTableManager get sales => $$SalesTableTableManager(_db, _db.sales);
$$SaleItemsTableTableManager get saleItems => $$SaleItemsTableTableManager(_db, _db.saleItems);
$$ExpensesTableTableManager get expenses => $$ExpensesTableTableManager(_db, _db.expenses);
$$DebtsTableTableManager get debts => $$DebtsTableTableManager(_db, _db.debts);
}
