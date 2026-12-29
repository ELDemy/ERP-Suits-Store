import '../domain/erp_enums.dart';

/// Lightweight projection of a `local_outbox_ops` row for dependency ordering.
final class OutboxOperationSummary {
  const OutboxOperationSummary({
    required this.operationId,
    required this.seqOrder,
    required this.status,
    required this.writes,
    required this.needs,
  });

  final String operationId;
  final int seqOrder;
  final OutboxStatus status;
  final Set<String> writes;
  final Set<String> needs;
}

/// Returns pending operations eligible to push in ascending [seqOrder].
///
/// Implements dependency-scoped failure holding (rule #32):
/// - Any `failed` op adds its `writes` to the blocked entity set.
/// - While scanning remaining pending ops in `seqOrder`, if an op's `needs` or
///   `writes` intersect the blocked set, that op is held back AND its own
///   `writes` are added to the blocked set (transitive propagation).
/// - Independent ops whose `needs`/`writes` do not touch blocked entities
///   remain eligible to push.
List<OutboxOperationSummary> selectEligibleOutboxOps(
  Iterable<OutboxOperationSummary> ops,
) {
  final ordered = ops.toList()
    ..sort((a, b) => a.seqOrder.compareTo(b.seqOrder));

  final blockedKeys = <String>{};
  for (final op in ordered) {
    if (op.status == OutboxStatus.failed) {
      blockedKeys.addAll(op.writes);
    }
  }

  final eligible = <OutboxOperationSummary>[];
  for (final op in ordered) {
    if (op.status != OutboxStatus.pending) continue;
    final blockedByNeed = op.needs.any(blockedKeys.contains);
    final blockedByWrite = op.writes.any(blockedKeys.contains);
    if (blockedByNeed || blockedByWrite) {
      blockedKeys.addAll(op.writes);
      continue;
    }
    eligible.add(op);
  }
  return eligible;
}

