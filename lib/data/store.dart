import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../jalali_utils.dart';
import '../notifications.dart';
import 'models.dart';

class BackupInfo {
  BackupInfo({
    required this.file,
    required this.at,
    required this.customers,
    required this.appts,
    this.services = 0,
    required this.sizeKb,
  });
  final File file;
  final DateTime at;
  final int customers;
  final int appts;
  final int services;
  final int sizeKb;
}

class LoginResult {
  LoginResult({this.restored = false, this.backup, this.isNew = false});
  final bool restored;
  final BackupInfo? backup;
  final bool isNew;
}

class AppStore extends ChangeNotifier {
  AppStore._();
  static final AppStore i = AppStore._();

  static const backupInterval = Duration(days: 3);
  static const backupKeep = 12;

  SharedPreferences? _prefs;
  String email = '';
  bool loaded = false;

  Salon? salon;
  List<Service> services = [];
  List<Customer> customers = [];
  List<Appt> appts = [];
  List<Txn> txns = [];
  List<StockItem> stock = [];
  List<GalleryItem> gallery = [];

  bool autoBackup = true;
  bool notificationsEnabled = true;
  int defaultReminder = 30;

  /// Device ringtone used for appointment alarms ('' = system default alarm).
  String ringtoneUri = '';
  String ringtoneTitle = '';
  DateTime? lastBackupAt;

  /// Whether the step-by-step tutorial has been completed/skipped.
  /// Defaults to true so only [bootstrap] enables it for fresh installs.
  bool tutorialSeen = true;

  bool get loggedIn => email.isNotEmpty;
  bool get hasSalon => salon != null;

  // ---- storage paths -----------------------------------------------------
  Future<Directory> _root() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}${Platform.pathSeparator}arayeshyar');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  static String _hash(String s) {
    var h = 0x811c9dc5;
    for (final c in s.codeUnits) {
      h ^= c;
      h = (h * 0x01000193) & 0xffffffff;
    }
    return h.toRadixString(16).padLeft(8, '0');
  }

  /// Collision-free, filesystem-safe key for an email address. The readable
  /// prefix keeps files recognisable while the hash guarantees that emails
  /// like `a.b@x.com` and `a_b@x.com` never share data or backups.
  String _key(String mail) {
    final clean = mail.toLowerCase().trim();
    final slug = clean.replaceAll(RegExp(r'[^a-z0-9]+'), '_');
    final short = slug.length > 28 ? slug.substring(0, 28) : slug;
    return '${short}_${_hash(clean)}';
  }

  /// Key format used by older versions (no hash suffix) — read only for
  /// migrating data that already exists on the device.
  String _legacyKey(String mail) {
    final clean = mail.toLowerCase().trim().replaceAll(RegExp(r'[^a-z0-9]'), '_');
    return clean.length > 48 ? clean.substring(0, 48) : clean;
  }

  /// Moves data/backups created by older versions under [mail] to the new
  /// collision-free key. Safe to call repeatedly.
  Future<void> _migrateLegacy(String mail) async {
    final old = _legacyKey(mail);
    final cur = _key(mail);
    if (old == cur) return;
    try {
      final root = await _root();
      final sep = Platform.pathSeparator;
      final oldData = File('${root.path}${sep}data_$old.json');
      final newData = File('${root.path}${sep}data_$cur.json');
      if (await oldData.exists() && !await newData.exists()) {
        await oldData.rename(newData.path);
      }
      final oldDir = Directory('${root.path}${sep}backups$sep$old');
      final newDir = Directory('${root.path}${sep}backups$sep$cur');
      if (await oldDir.exists()) {
        if (!await newDir.exists()) await newDir.create(recursive: true);
        final existing = (await newDir.list().toList()).whereType<File>().length;
        if (existing == 0) {
          await for (final e in oldDir.list()) {
            if (e is File) {
              final name = e.path.split(sep).last;
              await e.rename('${newDir.path}$sep$name');
            }
          }
          try {
            await oldDir.delete(recursive: true);
          } catch (_) {}
        }
      }
      final legacyTs = _prefs?.getInt('last_backup_$old');
      if (legacyTs != null && _prefs?.getInt('last_backup_$cur') == null) {
        await _prefs?.setInt('last_backup_$cur', legacyTs);
      }
    } catch (e) {
      debugPrint('legacy migrate failed: $e');
    }
  }

  Future<File> _dataFile(String mail) async {
    final root = await _root();
    return File('${root.path}${Platform.pathSeparator}data_${_key(mail)}.json');
  }

  Future<Directory> _backupDir(String mail) async {
    final root = await _root();
    final dir = Directory('${root.path}${Platform.pathSeparator}backups${Platform.pathSeparator}${_key(mail)}');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  // ---- lifecycle ---------------------------------------------------------
  Future<void> bootstrap() async {
    final prefs = await SharedPreferences.getInstance();
    _prefs = prefs;
    email = prefs.getString('session_email') ?? '';
    autoBackup = prefs.getBool('auto_backup') ?? true;
    notificationsEnabled = prefs.getBool('notif_enabled') ?? true;
    defaultReminder = prefs.getInt('default_reminder') ?? 30;
    ringtoneUri = prefs.getString('ringtone_uri') ?? '';
    ringtoneTitle = prefs.getString('ringtone_title') ?? '';
    tutorialSeen = prefs.getBool('tutorial_seen') ?? false;
    Notifier.soundUri = ringtoneUri;
    if (email.isNotEmpty) {
      await _loadFor(email);
    }
    loaded = true;
    notifyListeners();
    if (email.isNotEmpty) {
      if (notificationsEnabled) Notifier.resync(appts);
      _maybeAutoBackup();
    }
  }

  Future<void> _loadFor(String mail) async {
    _clearData();
    await _migrateLegacy(mail);
    final file = await _dataFile(mail);
    if (await file.exists()) {
      try {
        final json = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
        _applyJson(json);
      } catch (e) {
        debugPrint('data read failed: $e');
      }
    }
    final ts = _prefs?.getInt('last_backup_${_key(mail)}');
    lastBackupAt = ts == null ? null : DateTime.fromMillisecondsSinceEpoch(ts);
  }

  bool get _hasAnyData =>
      salon != null ||
      services.isNotEmpty ||
      customers.isNotEmpty ||
      appts.isNotEmpty ||
      txns.isNotEmpty ||
      stock.isNotEmpty ||
      gallery.isNotEmpty;

  void _clearData() {
    salon = null;
    services = [];
    customers = [];
    appts = [];
    txns = [];
    stock = [];
    gallery = [];
  }

  // ---- auth --------------------------------------------------------------
  Future<bool> hasBackup(String mail) async {
    await _migrateLegacy(mail.trim().toLowerCase());
    final dir = await _backupDir(mail);
    final files = await _backupFiles(dir);
    return files.isNotEmpty;
  }

  Future<List<File>> _backupFiles(Directory dir) async {
    final list = (await dir.list().toList())
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))
        .toList();
    list.sort((a, b) => b.path.compareTo(a.path));
    return list;
  }

  Future<BackupInfo> _infoFor(File f) async {
    int c = 0, a = 0, sv = 0;
    var at = (await f.stat()).modified;
    try {
      final json = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
      final saved = json['savedAt'];
      if (saved is String) at = DateTime.tryParse(saved) ?? at;
      final data = json['data'] as Map<String, dynamic>? ?? {};
      c = (data['customers'] as List?)?.length ?? 0;
      a = (data['appts'] as List?)?.length ?? 0;
      sv = (data['services'] as List?)?.length ?? 0;
    } catch (_) {}
    return BackupInfo(
      file: f,
      at: at,
      customers: c,
      appts: a,
      services: sv,
      sizeKb: ((await f.length()) / 1024).round(),
    );
  }

  Future<BackupInfo?> latestBackup(String mail) async {
    final normalized = mail.trim().toLowerCase();
    await _migrateLegacy(normalized);
    final dir = await _backupDir(normalized);
    final files = await _backupFiles(dir);
    if (files.isEmpty) return null;
    return _infoFor(files.first);
  }

  /// Signs in with an email. If a local backup exists and this device has no
  /// data for that email yet, the backup is restored automatically.
  Future<LoginResult> signIn(String mail) async {
    final normalized = mail.trim().toLowerCase();
    email = normalized;
    await _prefs?.setString('session_email', normalized);
    await _loadFor(normalized);
    final localHasData = _hasAnyData;

    final backup = await latestBackup(normalized);
    var restored = false;
    // Restore when this device has no usable data for the email yet (fresh
    // install, cleared data or an empty/corrupt data file).
    if (backup != null && !localHasData) {
      restored = await _restoreFromFile(backup.file);
      if (restored) {
        lastBackupAt = backup.at;
        await _prefs?.setInt(
            'last_backup_${_key(normalized)}', lastBackupAt!.millisecondsSinceEpoch);
      }
    }
    notifyListeners();
    if (restored && notificationsEnabled) Notifier.resync(appts);
    return LoginResult(
      restored: restored,
      backup: backup,
      isNew: !localHasData && backup == null,
    );
  }

  Future<void> signOut() async {
    // Make sure the latest changes are safe before clearing the session.
    if (autoBackup && email.isNotEmpty && _hasAnyData) {
      final now = DateTime.now();
      if (lastBackupAt == null || now.difference(lastBackupAt!) >= backupInterval) {
        await backupNow(auto: true);
      }
    }
    await _prefs?.remove('session_email');
    email = '';
    _clearData();
    lastBackupAt = null;
    notifyListeners();
  }

  // ---- persistence -------------------------------------------------------
  Map<String, dynamic> _snapshot() => {
        'version': 1,
        'email': email,
        'salon': salon?.toJson(),
        'services': services.map((e) => e.toJson()).toList(),
        'customers': customers.map((e) => e.toJson()).toList(),
        'appts': appts.map((e) => e.toJson()).toList(),
        'txns': txns.map((e) => e.toJson()).toList(),
        'stock': stock.map((e) => e.toJson()).toList(),
        'gallery': gallery.map((e) => e.toJson()).toList(),
      };

  void _applyJson(Map<String, dynamic> j) {
    final s = j['salon'];
    salon = s == null ? null : Salon.fromJson(Map<String, dynamic>.from(s as Map));
    services = ((j['services'] as List?) ?? [])
        .map((e) => Service.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    customers = ((j['customers'] as List?) ?? [])
        .map((e) => Customer.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    appts = ((j['appts'] as List?) ?? [])
        .map((e) => Appt.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    txns = ((j['txns'] as List?) ?? [])
        .map((e) => Txn.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    stock = ((j['stock'] as List?) ?? [])
        .map((e) => StockItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    gallery = ((j['gallery'] as List?) ?? [])
        .map((e) => GalleryItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Timer? _saveTimer;

  void _persist({bool immediate = false}) {
    notifyListeners();
    _saveTimer?.cancel();
    if (immediate) {
      _writeNow();
    } else {
      _saveTimer = Timer(const Duration(milliseconds: 250), _writeNow);
    }
  }

  Future<void> _writeNow({bool backup = true}) async {
    if (email.isEmpty) return;
    try {
      final file = await _dataFile(email);
      await file.writeAsString(jsonEncode(_snapshot()), flush: true);
    } catch (e) {
      debugPrint('save failed: $e');
    }
    if (backup) _maybeAutoBackup();
  }

  bool _backingUp = false;

  Future<void> _maybeAutoBackup() async {
    if (!autoBackup || email.isEmpty || _backingUp || !_hasAnyData) return;
    final now = DateTime.now();
    if (lastBackupAt != null && now.difference(lastBackupAt!) < backupInterval) return;
    await backupNow(auto: true);
  }

  // ---- backup ------------------------------------------------------------
  Future<BackupInfo?> backupNow({bool auto = false}) async {
    if (email.isEmpty || _backingUp) return null;
    _backingUp = true;
    try {
      final dir = await _backupDir(email);
      var stamp = DateTime.now().millisecondsSinceEpoch;
      var file = File('${dir.path}${Platform.pathSeparator}backup_$stamp.json');
      while (await file.exists()) {
        stamp += 1;
        file = File('${dir.path}${Platform.pathSeparator}backup_$stamp.json');
      }
      final payload = {
        'version': 1,
        'email': email,
        'savedAt': DateTime.now().toIso8601String(),
        'auto': auto,
        'data': _snapshot(),
      };
      await file.writeAsString(jsonEncode(payload), flush: true);

      // prune old backups
      final files = await _backupFiles(dir);
      for (var i = backupKeep; i < files.length; i++) {
        try {
          await files[i].delete();
        } catch (_) {}
      }

      lastBackupAt = DateTime.now();
      await _prefs?.setInt('last_backup_${_key(email)}', lastBackupAt!.millisecondsSinceEpoch);
      notifyListeners();
      return BackupInfo(
        file: file,
        at: lastBackupAt!,
        customers: customers.length,
        appts: appts.length,
        services: services.length,
        sizeKb: ((await file.length()) / 1024).round(),
      );
    } catch (e) {
      debugPrint('backup failed: $e');
      return null;
    } finally {
      _backingUp = false;
    }
  }

  Future<bool> _restoreFromFile(File file) async {
    try {
      final json = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      final data = json['data'] as Map<String, dynamic>?;
      if (data == null) return false;
      _applyJson(data);
      await _writeNow(backup: false);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('restore failed: $e');
      return false;
    }
  }

  Future<void> _afterRestore(BackupInfo b) async {
    lastBackupAt = b.at;
    await _prefs?.setInt(
        'last_backup_${_key(email)}', b.at.millisecondsSinceEpoch);
    if (notificationsEnabled) await Notifier.resync(appts);
    notifyListeners();
  }

  Future<bool> restoreFrom(BackupInfo b) async {
    final ok = await _restoreFromFile(b.file);
    if (ok) await _afterRestore(b);
    return ok;
  }

  Future<bool> restoreLatest() async {
    final b = await latestBackup(email);
    if (b == null) return false;
    final ok = await _restoreFromFile(b.file);
    if (ok) await _afterRestore(b);
    return ok;
  }

  Future<List<BackupInfo>> backups() async {
    await _migrateLegacy(email);
    final dir = await _backupDir(email);
    final files = await _backupFiles(dir);
    final out = <BackupInfo>[];
    for (final f in files.take(backupKeep)) {
      out.add(await _infoFor(f));
    }
    return out;
  }

  // ---- settings ----------------------------------------------------------
  Future<void> setAutoBackup(bool v) async {
    autoBackup = v;
    await _prefs?.setBool('auto_backup', v);
    notifyListeners();
    if (v) await _maybeAutoBackup();
  }

  Future<void> setNotifications(bool v) async {
    notificationsEnabled = v;
    await _prefs?.setBool('notif_enabled', v);
    if (v) {
      await Notifier.requestPermissions();
      await Notifier.resync(appts);
    } else {
      await Notifier.resync([]);
    }
    notifyListeners();
  }

  Future<void> setDefaultReminder(int minutes) async {
    defaultReminder = minutes;
    await _prefs?.setInt('default_reminder', minutes);
    notifyListeners();
  }

  Future<void> setTutorialSeen(bool v) async {
    tutorialSeen = v;
    await _prefs?.setBool('tutorial_seen', v);
    notifyListeners();
  }

  /// Chooses which device ringtone the appointment alarm should play.
  Future<void> setRingtone(String uri, String title) async {
    ringtoneUri = uri;
    ringtoneTitle = title;
    await _prefs?.setString('ringtone_uri', uri);
    await _prefs?.setString('ringtone_title', title);
    await Notifier.setSound(uri);
    if (notificationsEnabled) await Notifier.resync(appts);
    notifyListeners();
  }

  // ---- salon -------------------------------------------------------------
  Future<void> saveSalon(Salon s) async {
    salon = s;
    _persist(immediate: true);
  }

  // ---- services ----------------------------------------------------------
  void addService(Service s) {
    services.insert(0, s);
    _persist();
  }

  void updateService(Service s) {
    final i = services.indexWhere((e) => e.id == s.id);
    if (i >= 0) services[i] = s;
    _persist();
  }

  void deleteService(String id) {
    services.removeWhere((e) => e.id == id);
    _persist();
  }

  Service? serviceById(String id) {
    for (final s in services) {
      if (s.id == id) return s;
    }
    return null;
  }

  // ---- customers ---------------------------------------------------------
  void addCustomer(Customer c) {
    customers.insert(0, c);
    _persist();
  }

  void updateCustomer(Customer c) {
    final i = customers.indexWhere((e) => e.id == c.id);
    if (i >= 0) customers[i] = c;
    // keep appointment names in sync
    for (final a in appts) {
      if (a.customerId == c.id) a.customerName = c.name;
    }
    _persist();
  }

  void deleteCustomer(String id) {
    customers.removeWhere((e) => e.id == id);
    appts.removeWhere((e) => e.customerId == id);
    _persist();
  }

  Customer? customerById(String id) {
    for (final c in customers) {
      if (c.id == id) return c;
    }
    return null;
  }

  int visitsOf(String customerId) =>
      appts.where((a) => a.customerId == customerId && a.status != ApptStatus.canceled).length;

  int spentOf(String customerId) => appts
      .where((a) => a.customerId == customerId && a.status == ApptStatus.done)
      .fold(0, (p, e) => p + e.price);

  Appt? lastVisitOf(String customerId) {
    final list = appts
        .where((a) => a.customerId == customerId && a.status == ApptStatus.done)
        .toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
    return list.isEmpty ? null : list.first;
  }

  List<Appt> apptsOf(String customerId) {
    final list = appts.where((a) => a.customerId == customerId).toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
    return list;
  }

  // ---- appointments ------------------------------------------------------
  List<Appt> apptsOn(DateTime d) {
    final k = dayKey(d);
    final list = appts.where((a) => a.day == k).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    return list;
  }

  List<Appt> get upcoming {
    final now = DateTime.now();
    final list = appts
        .where((a) => a.status.isActive && a.dateTime.isAfter(now.subtract(const Duration(minutes: 1))))
        .toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
    return list;
  }

  bool hasConflict(String day, int start, int duration, {String? excludeId}) {
    final end = start + duration;
    return appts.any((a) =>
        a.day == day &&
        a.id != excludeId &&
        a.status.isActive &&
        start < a.end &&
        end > a.start);
  }

  List<Appt> conflictsFor(String day, int start, int duration, {String? excludeId}) {
    final end = start + duration;
    final list = appts
        .where((a) =>
            a.day == day &&
            a.id != excludeId &&
            a.status.isActive &&
            start < a.end &&
            end > a.start)
        .toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    return list;
  }

  int get _openMin => salon?.workStart ?? 9 * 60;
  int get _closeMin => salon?.workEnd ?? 21 * 60;

  List<int> freeSlots(String day, int duration, {String? excludeId, int step = 15}) {
    final out = <int>[];
    for (var t = _openMin; t + duration <= _closeMin; t += step) {
      if (!hasConflict(day, t, duration, excludeId: excludeId)) out.add(t);
    }
    return out;
  }

  void addAppt(Appt a) {
    appts.add(a);
    _persist();
    Notifier.scheduleFor(a);
  }

  void updateAppt(Appt a) {
    final i = appts.indexWhere((e) => e.id == a.id);
    if (i >= 0) appts[i] = a;
    _persist();
    Notifier.scheduleFor(a);
  }

  void deleteAppt(String id) {
    appts.removeWhere((e) => e.id == id);
    _persist();
    Notifier.cancelFor(id);
  }

  void setApptStatus(String id, ApptStatus status) {
    final i = appts.indexWhere((e) => e.id == id);
    if (i < 0) return;
    appts[i].status = status;
    _persist();
    Notifier.scheduleFor(appts[i]);
  }

  // ---- money -------------------------------------------------------------
  void addTxn(Txn t) {
    txns.insert(0, t);
    _persist();
  }

  void deleteTxn(String id) {
    txns.removeWhere((e) => e.id == id);
    _persist();
  }

  int incomeOn(DateTime d) {
    final k = dayKey(d);
    var sum = appts
        .where((a) => a.day == k && a.status == ApptStatus.done)
        .fold(0, (p, e) => p + e.price);
    sum += txns.where((t) => t.day == k && t.income).fold(0, (p, e) => p + e.amount);
    return sum;
  }

  int expenseOn(DateTime d) {
    final k = dayKey(d);
    return txns.where((t) => t.day == k && !t.income).fold(0, (p, e) => p + e.amount);
  }

  (DateTime, DateTime) get monthRange {
    final now = Jalali.now();
    final start = Jalali(now.year, now.month, 1).toDateTime();
    final nextMonth = now.month == 12
        ? Jalali(now.year + 1, 1, 1)
        : Jalali(now.year, now.month + 1, 1);
    return (dateOnly(start), dateOnly(nextMonth.toDateTime()));
  }

  (DateTime, DateTime) get prevMonthRange {
    final now = Jalali.now();
    final start = now.month == 1
        ? Jalali(now.year - 1, 12, 1)
        : Jalali(now.year, now.month - 1, 1);
    final end = Jalali(now.year, now.month, 1);
    return (dateOnly(start.toDateTime()), dateOnly(end.toDateTime()));
  }

  bool _inRange(String day, DateTime start, DateTime end) {
    final d = parseDayKey(day);
    return !d.isBefore(start) && d.isBefore(end);
  }

  int get monthIncome {
    final (s, e) = monthRange;
    var sum = appts
        .where((a) => a.status == ApptStatus.done && _inRange(a.day, s, e))
        .fold(0, (p, x) => p + x.price);
    sum += txns.where((t) => t.income && _inRange(t.day, s, e)).fold(0, (p, x) => p + x.amount);
    return sum;
  }

  int get monthExpense {
    final (s, e) = monthRange;
    return txns.where((t) => !t.income && _inRange(t.day, s, e)).fold(0, (p, x) => p + x.amount);
  }

  int get prevMonthIncome {
    final (s, e) = prevMonthRange;
    var sum = appts
        .where((a) => a.status == ApptStatus.done && _inRange(a.day, s, e))
        .fold(0, (p, x) => p + x.price);
    sum += txns.where((t) => t.income && _inRange(t.day, s, e)).fold(0, (p, x) => p + x.amount);
    return sum;
  }

  int get monthProfit => monthIncome - monthExpense;

  int get todayIncome => incomeOn(DateTime.now());

  double get growth {
    final prev = prevMonthIncome;
    if (prev == 0) return monthIncome > 0 ? 100 : 0;
    return ((monthIncome - prev) / prev) * 100;
  }

  /// daily income/expense for current Jalali month
  List<({int day, int income, int expense})> get monthSeries {
    final (s, e) = monthRange;
    final days = e.difference(s).inDays;
    final out = <({int day, int income, int expense})>[];
    for (var i = 0; i < days; i++) {
      final d = s.add(Duration(days: i));
      out.add((day: toJ(d).day, income: incomeOn(d), expense: expenseOn(d)));
    }
    return out;
  }

  int get monthDoneCount => appts
      .where((a) {
        final (s, e) = monthRange;
        return a.status == ApptStatus.done && _inRange(a.day, s, e);
      })
      .length;

  // ---- stock -------------------------------------------------------------
  void addStock(StockItem s) {
    stock.insert(0, s);
    _persist();
  }

  void updateStock(StockItem s) {
    final i = stock.indexWhere((e) => e.id == s.id);
    if (i >= 0) stock[i] = s;
    _persist();
  }

  void deleteStock(String id) {
    stock.removeWhere((e) => e.id == id);
    _persist();
  }

  // ---- gallery -----------------------------------------------------------
  void addGallery(GalleryItem g) {
    gallery.insert(0, g);
    _persist();
  }

  void deleteGallery(String id) {
    final item = gallery.where((e) => e.id == id).firstOrNull;
    gallery.removeWhere((e) => e.id == id);
    if (item != null) {
      try {
        final f = File(item.path);
        f.delete();
      } catch (_) {}
    }
    _persist();
  }

  // ---- images ------------------------------------------------------------
  Future<String> saveImage(File src) async {
    final root = await _root();
    final dir = Directory('${root.path}${Platform.pathSeparator}images');
    if (!await dir.exists()) await dir.create(recursive: true);
    final ext = src.path.contains('.') ? src.path.split('.').last : 'jpg';
    final dest = '${dir.path}${Platform.pathSeparator}img_${DateTime.now().microsecondsSinceEpoch}.$ext';
    await src.copy(dest);
    return dest;
  }

  // ---- totals ------------------------------------------------------------
  int get totalCustomers => customers.length;
  int get lowStockCount => stock.where((s) => s.low).length;
  int get todayApptCount => apptsOn(DateTime.now()).where((a) => a.status.isActive).length;
}
