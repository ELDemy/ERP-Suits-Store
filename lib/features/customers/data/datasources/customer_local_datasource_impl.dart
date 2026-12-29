import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../../domain/entities/customer_entity.dart';
import '../daos/customer_dao.dart';
import '../mappers/customer_mapper.dart';
import 'customer_local_datasource.dart';

final class CustomerLocalDataSourceImpl implements CustomerLocalDataSource {
  const CustomerLocalDataSourceImpl(this._dao);

  final CustomerDao _dao;

  @override
  Future<CustomerEntity> insert(CustomerEntity customer) async {
    await _dao.insertCustomer(customer.toInsertCompanion());
    return (await _dao.getById(customer.id)).toEntity();
  }

  @override
  Future<CustomerEntity?> findById({
    required String orgId,
    required String id,
  }) async =>
      (await _dao.findById(orgId: orgId, id: id))?.toEntity();

  @override
  Future<void> update(CustomerEntity customer) =>
      _dao.updateById(customer.id, customer.toUpdateCompanion());

  @override
  Future<void> archive({
    required String customerId,
    required ActingContext actor,
    required String archivedAt,
  }) =>
      _dao.updateById(
        customerId,
        CustomersCompanion(
          archivedAt: Value(archivedAt),
          editedAt: Value(archivedAt),
          updatedBy: Value(actor.employeeId),
          deviceId: Value(actor.deviceId),
        ),
      );

  @override
  Future<List<CustomerEntity>> findByPhone({
    required String orgId,
    required String normalizedPhone,
  }) async =>
      (await _dao.findByPhone(orgId: orgId, normalizedPhone: normalizedPhone))
          .map((row) => row.toEntity())
          .toList();

  @override
  Future<List<CustomerEntity>> listActive(String orgId) async =>
      (await _dao.listActive(orgId)).map((row) => row.toEntity()).toList();

  @override
  Future<List<CustomerEntity>> searchActive({
    required String orgId,
    required String normalizedQuery,
  }) async =>
      (await _dao.searchActive(orgId: orgId, normalizedQuery: normalizedQuery))
          .map((row) => row.toEntity())
          .toList();
}

