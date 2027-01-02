import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:suits_store/core/database/app_database.dart';

class _LegacyV3Db extends GeneratedDatabase {
  _LegacyV3Db(super.e);

  @override
  int get schemaVersion => 3;

  @override
  Iterable<TableInfo<Table, Object?>> get allTables => const [];

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await customStatement('''
            CREATE TABLE organizations (
              id TEXT NOT NULL PRIMARY KEY,
              name TEXT NOT NULL,
              logo_path TEXT,
              palette_json TEXT,
              default_locale TEXT NOT NULL DEFAULT 'ar',
              currency_code TEXT NOT NULL DEFAULT 'EGP',
              settings_json TEXT NOT NULL DEFAULT '{}',
              created_at TEXT NOT NULL,
              edited_at TEXT NOT NULL,
              archived_at TEXT,
              sync_seq INTEGER NOT NULL DEFAULT 0,
              created_by TEXT,
              updated_by TEXT,
              device_id TEXT
            )
          ''');
          await customStatement('''
            CREATE TABLE branches (
              id TEXT NOT NULL PRIMARY KEY,
              org_id TEXT NOT NULL,
              branch_num INTEGER NOT NULL,
              name TEXT NOT NULL,
              phone TEXT,
              address TEXT,
              is_active INTEGER NOT NULL DEFAULT 1,
              created_at TEXT NOT NULL,
              edited_at TEXT NOT NULL,
              archived_at TEXT,
              sync_seq INTEGER NOT NULL DEFAULT 0,
              created_by TEXT,
              updated_by TEXT,
              device_id TEXT,
              UNIQUE(org_id, branch_num)
            )
          ''');
          await customStatement('''
            CREATE TABLE roles (
              id TEXT NOT NULL PRIMARY KEY,
              org_id TEXT NOT NULL,
              name_ar TEXT NOT NULL,
              name_en TEXT NOT NULL,
              max_discount_percent INTEGER,
              is_system_default INTEGER NOT NULL DEFAULT 0,
              created_at TEXT NOT NULL,
              edited_at TEXT NOT NULL,
              archived_at TEXT,
              sync_seq INTEGER NOT NULL DEFAULT 0,
              created_by TEXT,
              updated_by TEXT,
              device_id TEXT
            )
          ''');
          await customStatement('''
            CREATE TABLE employees (
              id TEXT NOT NULL PRIMARY KEY,
              org_id TEXT NOT NULL,
              auth_user_id TEXT UNIQUE,
              branch_id TEXT NOT NULL REFERENCES branches(id),
              role_id TEXT NOT NULL REFERENCES roles(id),
              name TEXT NOT NULL,
              username TEXT,
              phone TEXT,
              pin_hash TEXT,
              pin_salt TEXT,
              is_active INTEGER NOT NULL DEFAULT 1,
              created_at TEXT NOT NULL,
              edited_at TEXT NOT NULL,
              archived_at TEXT,
              sync_seq INTEGER NOT NULL DEFAULT 0,
              created_by TEXT,
              updated_by TEXT,
              device_id TEXT
            )
          ''');
          await customStatement('''
            CREATE TABLE local_auth_pins (
              employee_id TEXT NOT NULL,
              device_id TEXT NOT NULL,
              pin_hash TEXT NOT NULL,
              salt TEXT NOT NULL,
              updated_at TEXT NOT NULL,
              PRIMARY KEY (employee_id, device_id)
            )
          ''');
          await customStatement('''
            INSERT INTO organizations (id, name, created_at, edited_at)
            VALUES ('org-1', 'Five Star', '2026-01-01T00:00:00Z', '2026-01-01T00:00:00Z')
          ''');
          await customStatement('''
            INSERT INTO branches (id, org_id, branch_num, name, created_at, edited_at)
            VALUES ('br-1', 'org-1', 1, 'Main', '2026-01-01T00:00:00Z', '2026-01-01T00:00:00Z')
          ''');
          await customStatement('''
            INSERT INTO roles (id, org_id, name_ar, name_en, created_at, edited_at)
            VALUES ('role-1', 'org-1', 'مالك', 'Owner', '2026-01-01T00:00:00Z', '2026-01-01T00:00:00Z')
          ''');
          await customStatement('''
            INSERT INTO employees (
              id, org_id, auth_user_id, branch_id, role_id, name, username,
              pin_hash, pin_salt, is_active, created_at, edited_at
            ) VALUES (
              'emp-1', 'org-1', 'auth-1', 'br-1', 'role-1', 'Owner', 'owner',
              'pbkdf2_sha256\$100\$abc', '001122', 1, '2026-01-01T00:00:00Z', '2026-01-01T00:00:00Z'
            )
          ''');
          await customStatement('''
            INSERT INTO local_auth_pins (employee_id, device_id, pin_hash, salt, updated_at)
            VALUES ('emp-1', 'dev-1', 'pbkdf2_sha256\$100\$abc', '001122', '2026-01-01T00:00:00Z')
          ''');
        },
      );
}

void main() {
  test('upgrades v3 SQLite schema to v5 dropping employees PIN columns, clearing old PINs, and creating product_colors',
      () async {
    final tempDir = await Directory.systemTemp.createTemp('erp_v3_v5_test_');
    addTearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });
    final dbFile = File(p.join(tempDir.path, 'legacy.sqlite'));

    final legacy = _LegacyV3Db(NativeDatabase(dbFile));
    await legacy.doWhenOpened((_) {});
    await legacy.close();

    final db = AppDatabase(NativeDatabase(dbFile));
    addTearDown(db.close);

    final columns = await db.customSelect('PRAGMA table_info(employees)').get();
    final colNames = columns.map((r) => r.read<String>('name')).toList();
    expect(colNames, isNot(contains('pin_hash')));
    expect(colNames, isNot(contains('pin_salt')));
    expect(colNames, contains('username'));

    final colorColumns =
        await db.customSelect('PRAGMA table_info(product_colors)').get();
    final colorColNames = colorColumns.map((r) => r.read<String>('name')).toList();
    expect(colorColNames, containsAll(['id', 'org_id', 'name', 'name_search', 'code']));

    final empRows = await db.select(db.employees).get();
    expect(empRows, hasLength(1));
    expect(empRows.single.username, 'owner');

    final verifierRows = await db.select(db.localAuthPins).get();
    expect(verifierRows, isEmpty);
  });
}
