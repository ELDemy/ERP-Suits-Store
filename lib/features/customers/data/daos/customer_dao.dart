import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/order_tables.dart';

part 'customer_dao.g.dart';

@DriftAccessor(tables: [Customers])
class CustomerDao extends DatabaseAccessor<AppDatabase>
    with _$CustomerDaoMixin {
  CustomerDao(super.db);

  Future<void> insertCustomer(CustomersCompanion companion) =>
      into(customers).insert(companion);

  Future<Customer?> findById({required String orgId, required String id}) =>
      (select(customers)
            ..where((t) => t.id.equals(id) & t.orgId.equals(orgId)))
          .getSingleOrNull();

  Future<Customer> getById(String id) =>
      (select(customers)..where((t) => t.id.equals(id))).getSingle();

  Future<void> updateById(String id, CustomersCompanion companion) =>
      (update(customers)..where((t) => t.id.equals(id))).write(companion);

  Future<List<Customer>> findByPhone({
    required String orgId,
    required String normalizedPhone,
  }) =>
      (select(customers)
            ..where(
              (t) =>
                  t.orgId.equals(orgId) &
                  t.archivedAt.isNull() &
                  (t.primaryPhone.equals(normalizedPhone) |
                      t.secondaryPhone.equals(normalizedPhone)),
            ))
          .get();

  Future<List<Customer>> listActive(String orgId) => (select(customers)
        ..where((t) => t.orgId.equals(orgId) & t.archivedAt.isNull())
        ..orderBy([(t) => OrderingTerm.asc(t.name)]))
      .get();

  Future<List<Customer>> searchActive({
    required String orgId,
    required String normalizedQuery,
  }) {
    final pattern = '%$normalizedQuery%';
    return (select(customers)
          ..where(
            (t) =>
                t.orgId.equals(orgId) &
                t.archivedAt.isNull() &
                (t.nameSearch.like(pattern) |
                    t.primaryPhone.like(pattern) |
                    t.secondaryPhone.like(pattern)),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
  }
}

