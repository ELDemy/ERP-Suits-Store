import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:suits_store/core/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.inMemory();
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> seedMinimalHierarchy() async {
    const now = '2026-12-28T08:00:00Z';
    await db.into(db.organizations).insert(
          OrganizationsCompanion.insert(
            id: 'org-1',
            name: 'Five Star',
            createdAt: now,
            editedAt: now,
          ),
        );
    await db.into(db.branches).insert(
          BranchesCompanion.insert(
            id: 'branch-1',
            orgId: 'org-1',
            branchNum: 1,
            name: 'Main Branch',
            createdAt: now,
            editedAt: now,
          ),
        );
    await db.into(db.roles).insert(
          RolesCompanion.insert(
            id: 'role-owner',
            orgId: 'org-1',
            nameAr: 'مالك',
            nameEn: 'Owner',
            isSystemDefault: const Value(true),
            createdAt: now,
            editedAt: now,
          ),
        );
    await db.into(db.employees).insert(
          EmployeesCompanion.insert(
            id: 'emp-1',
            orgId: 'org-1',
            branchId: 'branch-1',
            roleId: 'role-owner',
            name: 'Ahmed',
            createdAt: now,
            editedAt: now,
          ),
        );
    await db.into(db.productCategories).insert(
          ProductCategoriesCompanion.insert(
            id: 'cat-suit',
            orgId: 'org-1',
            nameAr: 'بدل',
            nameEn: 'Suits',
            codePrefix: 'SUIT',
            createdAt: now,
            editedAt: now,
          ),
        );
    await db.into(db.products).insert(
          ProductsCompanion.insert(
            id: 'prod-1',
            orgId: 'org-1',
            categoryId: 'cat-suit',
            name: 'Classic Black Suit',
            nameSearch: 'classic black suit',
            isRentable: const Value(true),
            salePrice: const Value(300000),
            rentalPrice: const Value(100000),
            defaultDeposit: const Value(50000),
            createdAt: now,
            editedAt: now,
          ),
        );
    await db.into(db.productVariants).insert(
          ProductVariantsCompanion.insert(
            id: 'var-1',
            orgId: 'org-1',
            productId: 'prod-1',
            color: 'Black',
            size: '48',
            createdAt: now,
            editedAt: now,
          ),
        );
    await db.into(db.customers).insert(
          CustomersCompanion.insert(
            id: 'cust-1',
            orgId: 'org-1',
            name: 'Mohamed',
            nameSearch: 'mohamed',
            primaryPhone: '01001234567',
            createdAt: now,
            editedAt: now,
          ),
        );
  }

  test('allows non-unique barcodes locally for offline collision safety', () async {
    await seedMinimalHierarchy();
    const now = '2026-12-28T08:00:00Z';

    await db.into(db.physicalUnits).insert(
          PhysicalUnitsCompanion.insert(
            id: 'unit-1',
            orgId: 'org-1',
            variantId: 'var-1',
            branchId: 'branch-1',
            barcode: 'SUIT-BLK48-112-0001',
            status: 'available',
            createdAt: now,
            editedAt: now,
          ),
        );
    await db.into(db.physicalUnits).insert(
          PhysicalUnitsCompanion.insert(
            id: 'unit-2',
            orgId: 'org-1',
            variantId: 'var-1',
            branchId: 'branch-1',
            barcode: 'SUIT-BLK48-112-0001',
            status: 'available',
            createdAt: now,
            editedAt: now,
          ),
        );

    final matches = await (db.select(db.physicalUnits)
          ..where((u) => u.barcode.equals('SUIT-BLK48-112-0001')))
        .get();
    expect(matches, hasLength(2));
  });

  test('enforces unique invoice_number per org and deposit order_line_id check', () async {
    await seedMinimalHierarchy();
    const now = '2026-12-28T08:00:00Z';

    await db.into(db.orders).insert(
          OrdersCompanion.insert(
            id: 'ord-1',
            orgId: 'org-1',
            branchId: 'branch-1',
            customerId: 'cust-1',
            orderType: 'rental',
            invoiceNumber: '01002000001',
            subtotal: 100000,
            totalAmount: 100000,
            status: 'active',
            createdAt: now,
            editedAt: now,
          ),
        );

    // Duplicate invoice number in same org must fail.
    await expectLater(
      db.into(db.orders).insert(
            OrdersCompanion.insert(
              id: 'ord-2',
              orgId: 'org-1',
              branchId: 'branch-1',
              customerId: 'cust-1',
              orderType: 'rental',
              invoiceNumber: '01002000001',
              subtotal: 100000,
              totalAmount: 100000,
              status: 'active',
              createdAt: now,
              editedAt: now,
            ),
          ),
      throwsA(isA<Exception>()),
    );

    // deposit_in without order_line_id must fail CHECK constraint.
    await expectLater(
      db.into(db.payments).insert(
            PaymentsCompanion.insert(
              id: 'pay-bad',
              orgId: 'org-1',
              branchId: 'branch-1',
              orderId: 'ord-1',
              kind: 'deposit_in',
              method: 'cash',
              amount: 50000,
              recordedAt: now,
              createdAt: now,
              editedAt: now,
            ),
          ),
      throwsA(isA<Exception>()),
    );
  });

  test('enforces canonical line ordering on unit_conflicts', () async {
    await seedMinimalHierarchy();
    const now = '2026-12-28T08:00:00Z';

    await db.into(db.physicalUnits).insert(
          PhysicalUnitsCompanion.insert(
            id: 'unit-1',
            orgId: 'org-1',
            variantId: 'var-1',
            branchId: 'branch-1',
            barcode: 'SUIT-BLK48-12-0001',
            status: 'available',
            createdAt: now,
            editedAt: now,
          ),
        );
    await db.into(db.orders).insert(
          OrdersCompanion.insert(
            id: 'ord-1',
            orgId: 'org-1',
            branchId: 'branch-1',
            customerId: 'cust-1',
            orderType: 'rental',
            invoiceNumber: '01002000001',
            subtotal: 100000,
            totalAmount: 100000,
            status: 'active',
            createdAt: now,
            editedAt: now,
          ),
        );
    for (final lineId in ['line-a', 'line-b']) {
      await db.into(db.orderLines).insert(
            OrderLinesCompanion.insert(
              id: lineId,
              orgId: 'org-1',
              branchId: 'branch-1',
              orderId: 'ord-1',
              physicalUnitId: const Value('unit-1'),
              unitPrice: 100000,
              stage: 'booked',
              createdAt: now,
              editedAt: now,
            ),
          );
    }

    // Swapped order_line_a_id > order_line_b_id must fail CHECK constraint.
    await expectLater(
      db.into(db.unitConflicts).insert(
            UnitConflictsCompanion.insert(
              id: 'conf-bad',
              orgId: 'org-1',
              branchId: 'branch-1',
              physicalUnitId: 'unit-1',
              conflictType: 'rental_overlap',
              orderLineAId: 'line-b',
              orderLineBId: 'line-a',
              createdAt: now,
              editedAt: now,
            ),
          ),
      throwsA(isA<Exception>()),
    );

    await db.into(db.unitConflicts).insert(
          UnitConflictsCompanion.insert(
            id: 'conf-ok',
            orgId: 'org-1',
            branchId: 'branch-1',
            physicalUnitId: 'unit-1',
            conflictType: 'rental_overlap',
            orderLineAId: 'line-a',
            orderLineBId: 'line-b',
            createdAt: now,
            editedAt: now,
          ),
        );

    final conflicts = await db.select(db.unitConflicts).get();
    expect(conflicts, hasLength(1));
  });
}
