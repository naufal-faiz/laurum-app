import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laurum/core/domain/domain_enums.dart';
import 'package:laurum/core/domain/proposal.dart';
import 'package:laurum/core/domain/repositories/proposal_repository.dart';
import 'package:laurum/core/services/transactional_memory.dart';
import 'package:laurum/features/proposals/data/proposal_fixtures.dart';

final proposalSeedProvider = Provider<List<Proposal>?>((ref) => null);

class InMemoryProposalRepository extends Notifier<List<Proposal>>
    with TransactionalMemory<List<Proposal>>
    implements ProposalRepository {
  void clearLocalData() => state = const [];
  @override
  List<Proposal> build() => List.unmodifiable(ref.watch(proposalSeedProvider) ?? proposalFixtures);

  @override
  Future<List<Proposal>> getProposals({ProposalStatus? status}) async {
    final rows = state.where((p) => p.deletedAt == null);
    if (status == null) return List.unmodifiable(rows);
    return rows.where((p) => p.status == status).toList();
  }

  @override
  Future<Proposal?> getProposalById(String id) async {
    final match = state.where((p) => p.id == id && p.deletedAt == null);
    return match.isEmpty ? null : match.first;
  }

  @override
  Stream<Proposal?> watchProposalById(String id) => Stream.multi((controller) {
    void emit(List<Proposal> rows) =>
        controller.add(rows.where((p) => p.id == id && p.deletedAt == null).firstOrNull);
    controller.onCancel = listenSelf((_, rows) => emit(rows));
    emit(state);
  });

  @override
  Future<void> saveProposal(Proposal proposal) async {
    final idx = state.indexWhere((p) => p.id == proposal.id);
    if (idx >= 0) {
      state = List.unmodifiable([
        for (var i = 0; i < state.length; i++)
          if (i == idx) proposal else state[i],
      ]);
    } else {
      state = List.unmodifiable([...state, proposal]);
    }
  }

  @override
  Future<void> updateProposalStatus(
    String id,
    ProposalStatus status, {
    String? orderId,
  }) async {
    if (!state.any((p) => p.id == id)) throw StateError('Proposal not found');
    state = List.unmodifiable([
      for (final p in state)
        if (p.id == id) p.withStatus(status, orderId: orderId) else p,
    ]);
  }
}

final inMemoryProposalRepositoryProvider =
    NotifierProvider<InMemoryProposalRepository, List<Proposal>>(
      InMemoryProposalRepository.new,
    );
