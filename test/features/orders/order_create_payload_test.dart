import 'package:flutter_test/flutter_test.dart';
import 'package:suits_store/core/domain/erp_enums.dart';
import 'package:suits_store/core/sync/sync_constants.dart';
import 'package:suits_store/features/orders/data/mappers/order_mapper.dart';
import 'package:suits_store/features/orders/domain/entities/order_entities.dart';

void main() {
  test('OrderEntity.toCreatePayload includes full lines array for RPC', () {
    const order = OrderEntity(
      id: 'ord-1',
      orgId: 'org-1',
      branchId: 'br-1',
      customerId: 'cust-1',
      orderType: OrderType.rental,
      invoiceNumber: '01001000001',
      subtotal: 150000,
      discountAmount: 0,
      totalAmount: 150000,
      status: OrderStatus.active,
    );
    const line = OrderLineEntity(
      id: 'line-1',
      orgId: 'org-1',
      branchId: 'br-1',
      orderId: 'ord-1',
      physicalUnitId: 'unit-1',
      unitPrice: 150000,
      securityDeposit: 50000,
      damageFee: 0,
      stage: OrderLineStage.booked,
      fittingDate: '2026-12-30',
      handoverDate: '2027-01-02',
      returnDueDate: '2027-01-05',
      blockedFrom: '2027-01-02',
      blockedTo: '2027-01-07',
    );

    final payload = order.toCreatePayload(
      lineIds: const ['line-1'],
      lines: const [line],
      createdAt: '2026-12-29T18:00:00Z',
    );

    expect(payload[SyncPayloadKeys.orderId], 'ord-1');
    expect(payload[SyncPayloadKeys.lineIds], ['line-1']);
    final lines = payload[SyncPayloadKeys.lines]! as List<Map<String, Object?>>;
    expect(lines, hasLength(1));
    expect(lines.first[SyncPayloadKeys.id], 'line-1');
    expect(lines.first[SyncPayloadKeys.physicalUnitId], 'unit-1');
    expect(lines.first[SyncPayloadKeys.unitPrice], 150000);
    expect(lines.first[SyncPayloadKeys.securityDeposit], 50000);
    expect(lines.first[SyncPayloadKeys.fittingDate], '2026-12-30');
    expect(lines.first[SyncPayloadKeys.handoverDate], '2027-01-02');
    expect(lines.first[SyncPayloadKeys.returnDueDate], '2027-01-05');
    expect(lines.first[SyncPayloadKeys.blockedFrom], '2027-01-02');
    expect(lines.first[SyncPayloadKeys.blockedTo], '2027-01-07');
  });
}
