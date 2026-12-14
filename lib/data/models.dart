import 'package:flutter/material.dart';

import '../app_theme.dart';

enum ApptStatus { reserved, pending, done, canceled, noShow }

extension ApptStatusX on ApptStatus {
  String get label => switch (this) {
        ApptStatus.reserved => 'رزرو شده',
        ApptStatus.pending => 'در انتظار',
        ApptStatus.done => 'انجام شده',
        ApptStatus.canceled => 'لغو شده',
        ApptStatus.noShow => 'عدم مراجعه',
      };

  Color get color => switch (this) {
        ApptStatus.reserved => C.accent,
        ApptStatus.pending => C.amber,
        ApptStatus.done => C.mint,
        ApptStatus.canceled => C.rose,
        ApptStatus.noShow => C.ink3,
      };

  String get key => name;

  static ApptStatus fromKey(String? k) =>
      ApptStatus.values.firstWhere((e) => e.name == k, orElse: () => ApptStatus.reserved);

  bool get isActive => this == ApptStatus.reserved || this == ApptStatus.pending;
}

String newId() =>
    DateTime.now().microsecondsSinceEpoch.toString() +
    (100 + (DateTime.now().millisecond % 900)).toString();

class Salon {
  Salon({
    required this.name,
    required this.owner,
    this.phone = '',
    this.address = '',
    this.workStart = 9 * 60,
    this.workEnd = 21 * 60,
    this.createdAt,
  });

  String name;
  String owner;
  String phone;
  String address;
  int workStart;
  int workEnd;
  DateTime? createdAt;

  Map<String, dynamic> toJson() => {
        'name': name,
        'owner': owner,
        'phone': phone,
        'address': address,
        'workStart': workStart,
        'workEnd': workEnd,
        'createdAt': createdAt?.toIso8601String(),
      };

  factory Salon.fromJson(Map<String, dynamic> j) => Salon(
        name: j['name'] ?? '',
        owner: j['owner'] ?? '',
        phone: j['phone'] ?? '',
        address: j['address'] ?? '',
        workStart: j['workStart'] ?? 540,
        workEnd: j['workEnd'] ?? 1260,
        createdAt: j['createdAt'] == null ? null : DateTime.tryParse(j['createdAt']),
      );
}

class Service {
  Service({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.duration,
    this.note = '',
    this.active = true,
  });

  String id;
  String name;
  String category;
  int price;
  int duration; // minutes
  String note;
  bool active;

  Service copyWith({String? name, String? category, int? price, int? duration, String? note}) =>
      Service(
        id: id,
        name: name ?? this.name,
        category: category ?? this.category,
        price: price ?? this.price,
        duration: duration ?? this.duration,
        note: note ?? this.note,
        active: active,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'price': price,
        'duration': duration,
        'note': note,
        'active': active,
      };

  factory Service.fromJson(Map<String, dynamic> j) => Service(
        id: j['id'] ?? newId(),
        name: j['name'] ?? '',
        category: j['category'] ?? 'مو',
        price: (j['price'] ?? 0) as int,
        duration: (j['duration'] ?? 30) as int,
        note: j['note'] ?? '',
        active: j['active'] ?? true,
      );
}

class Customer {
  Customer({
    required this.id,
    required this.name,
    this.phone = '',
    this.tag = 'فعال',
    this.note = '',
    this.photo = '',
    this.balance = 0,
    this.createdAt,
  });

  String id;
  String name;
  String phone;
  String tag; // فعال / وفادار / غیرفعال / دارای بدهی
  String note;
  String photo;
  int balance; // >0 debt, <0 credit
  DateTime? createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'tag': tag,
        'note': note,
        'photo': photo,
        'balance': balance,
        'createdAt': createdAt?.toIso8601String(),
      };

  factory Customer.fromJson(Map<String, dynamic> j) => Customer(
        id: j['id'] ?? newId(),
        name: j['name'] ?? '',
        phone: j['phone'] ?? '',
        tag: j['tag'] ?? 'فعال',
        note: j['note'] ?? '',
        photo: j['photo'] ?? '',
        balance: (j['balance'] ?? 0) as int,
        createdAt: j['createdAt'] == null ? null : DateTime.tryParse(j['createdAt']),
      );
}

class Appt {
  Appt({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.serviceId,
    required this.serviceName,
    required this.day,
    required this.start,
    required this.duration,
    required this.price,
    this.note = '',
    this.status = ApptStatus.reserved,
    this.reminder = true,
    this.reminderMin = 30,
    this.createdAt,
  });

  String id;
  String customerId;
  String customerName;
  String serviceId;
  String serviceName;
  String day; // yyyy-MM-dd
  int start; // minutes from midnight
  int duration; // minutes
  int price;
  String note;
  ApptStatus status;
  bool reminder;
  int reminderMin;
  DateTime? createdAt;

  int get end => start + duration;
  DateTime get dateTime => DateTime(
        int.parse(day.split('-')[0]),
        int.parse(day.split('-')[1]),
        int.parse(day.split('-')[2]),
        start ~/ 60,
        start % 60,
      );

  bool get isPast => dateTime.isBefore(DateTime.now());

  Map<String, dynamic> toJson() => {
        'id': id,
        'customerId': customerId,
        'customerName': customerName,
        'serviceId': serviceId,
        'serviceName': serviceName,
        'day': day,
        'start': start,
        'duration': duration,
        'price': price,
        'note': note,
        'status': status.key,
        'reminder': reminder,
        'reminderMin': reminderMin,
        'createdAt': createdAt?.toIso8601String(),
      };

  factory Appt.fromJson(Map<String, dynamic> j) => Appt(
        id: j['id'] ?? newId(),
        customerId: j['customerId'] ?? '',
        customerName: j['customerName'] ?? '',
        serviceId: j['serviceId'] ?? '',
        serviceName: j['serviceName'] ?? '',
        day: j['day'] ?? '2026-01-01',
        start: (j['start'] ?? 540) as int,
        duration: (j['duration'] ?? 30) as int,
        price: (j['price'] ?? 0) as int,
        note: j['note'] ?? '',
        status: ApptStatusX.fromKey(j['status']),
        reminder: j['reminder'] ?? true,
        reminderMin: (j['reminderMin'] ?? 30) as int,
        createdAt: j['createdAt'] == null ? null : DateTime.tryParse(j['createdAt']),
      );
}

class Txn {
  Txn({
    required this.id,
    required this.title,
    required this.amount,
    required this.day,
    this.income = true,
    this.category = '',
  });

  String id;
  String title;
  int amount;
  String day;
  bool income;
  String category;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'amount': amount,
        'day': day,
        'income': income,
        'category': category,
      };

  factory Txn.fromJson(Map<String, dynamic> j) => Txn(
        id: j['id'] ?? newId(),
        title: j['title'] ?? '',
        amount: (j['amount'] ?? 0) as int,
        day: j['day'] ?? '2026-01-01',
        income: j['income'] ?? true,
        category: j['category'] ?? '',
      );
}

class StockItem {
  StockItem({
    required this.id,
    required this.name,
    required this.qty,
    required this.minQty,
    this.unit = 'عدد',
    this.price = 0,
  });

  String id;
  String name;
  int qty;
  int minQty;
  String unit;
  int price;

  bool get low => qty <= minQty;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'qty': qty,
        'minQty': minQty,
        'unit': unit,
        'price': price,
      };

  factory StockItem.fromJson(Map<String, dynamic> j) => StockItem(
        id: j['id'] ?? newId(),
        name: j['name'] ?? '',
        qty: (j['qty'] ?? 0) as int,
        minQty: (j['minQty'] ?? 0) as int,
        unit: j['unit'] ?? 'عدد',
        price: (j['price'] ?? 0) as int,
      );
}

class GalleryItem {
  GalleryItem({
    required this.id,
    required this.title,
    required this.category,
    required this.path,
    this.note = '',
    this.createdAt,
  });

  String id;
  String title;
  String category;
  String path;
  String note;
  DateTime? createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'path': path,
        'note': note,
        'createdAt': createdAt?.toIso8601String(),
      };

  factory GalleryItem.fromJson(Map<String, dynamic> j) => GalleryItem(
        id: j['id'] ?? newId(),
        title: j['title'] ?? '',
        category: j['category'] ?? 'مو',
        path: j['path'] ?? '',
        note: j['note'] ?? '',
        createdAt: j['createdAt'] == null ? null : DateTime.tryParse(j['createdAt']),
      );
}

const serviceCategories = ['مو', 'رنگ', 'کوتاهی', 'ناخن', 'مراقبت', 'میکاپ'];
const customerTags = ['فعال', 'وفادار', 'غیرفعال', 'دارای بدهی'];
