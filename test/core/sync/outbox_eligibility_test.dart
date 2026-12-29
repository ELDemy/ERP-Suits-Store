import 'package:flutter_test/flutter_test.dart';
import 'package:suits_store/core/domain/erp_enums.dart';
import 'package:suits_store/core/sync/outbox_eligibility.dart';

void main() {
  test('dependency-scoped holding blocks only transitive dependents', () {
    final ops = [
      const OutboxOperationSummary(
        operationId: 'op-1',
        seqOrder: 1,
        status: OutboxStatus.failed,
        writes: {'order:1'},
        needs: {},
      ),
      const OutboxOperationSummary(
        operationId: 'op-2',
        seqOrder: 2,
        status: OutboxStatus.pending,
        writes: {'order_line:1'},
        needs: {'order:1'},
      ),
      const OutboxOperationSummary(
        operationId: 'op-3',
        seqOrder: 3,
        status: OutboxStatus.pending,
        writes: {'payment:1'},
        needs: {'order_line:1'},
      ),
      const OutboxOperationSummary(
        operationId: 'op-4',
        seqOrder: 4,
        status: OutboxStatus.pending,
        writes: {'customer:2'},
        needs: {},
      ),
      const OutboxOperationSummary(
        operationId: 'op-5',
        seqOrder: 5,
        status: OutboxStatus.pending,
        writes: {'order:1'},
        needs: {},
      ),
    ];

    final eligible = selectEligibleOutboxOps(ops);
    expect(eligible.map((op) => op.operationId).toList(), ['op-4']);
  });

  test('ignores done and syncing operations and preserves seqOrder', () {
    final ops = [
      const OutboxOperationSummary(
        operationId: 'late',
        seqOrder: 10,
        status: OutboxStatus.pending,
        writes: {'b'},
        needs: {},
      ),
      const OutboxOperationSummary(
        operationId: 'done-op',
        seqOrder: 1,
        status: OutboxStatus.done,
        writes: {'a'},
        needs: {},
      ),
      const OutboxOperationSummary(
        operationId: 'syncing-op',
        seqOrder: 2,
        status: OutboxStatus.syncing,
        writes: {'c'},
        needs: {},
      ),
      const OutboxOperationSummary(
        operationId: 'early',
        seqOrder: 3,
        status: OutboxStatus.pending,
        writes: {'a'},
        needs: {},
      ),
    ];

    final eligible = selectEligibleOutboxOps(ops);
    expect(eligible.map((op) => op.operationId).toList(), ['early', 'late']);
  });
}

