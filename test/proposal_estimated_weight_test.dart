import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laurum/core/domain/customer.dart';
import 'package:laurum/core/domain/domain_enums.dart';
import 'package:laurum/core/domain/proposal.dart';
import 'package:laurum/core/services/contact_source.dart';
import 'package:laurum/core/services/repository_providers.dart';
import 'package:laurum/features/orders/state/antrean_data.dart';
import 'package:laurum/features/orders/state/antrean_search.dart';
import 'package:laurum/features/proposals/data/in_memory_proposal_repository.dart';
import 'package:laurum/features/proposals/state/proposal_review.dart';
import 'package:laurum/main_dummy.dart';

void main() {
  Proposal seed(int? grams, {String service = 'srv-003', String address = ''}) => Proposal(
    id: 'weight-test',
    ownerId: 'owner',
    createdAt: DateTime(2026),
    status: ProposalStatus.menunggu,
    sourceText: 'Cuci pakaian',
    customerName: 'Sari',
    phone: '081234567890',
    address: address,
    serviceId: service,
    estimatedWeightGrams: grams,
  );

  ProviderContainer scope(int? grams, {String service = 'srv-003', ContactSource? contacts}) {
    final container = ProviderContainer(
      overrides: [
        ...dummyOverrides(contactSource: contacts),
        proposalSeedProvider.overrideWithValue([
          seed(grams, service: service),
        ]),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  for (final entry in <int?, String>{null: '', 2000: '2', 2500: '2,5', 500: '0,5'}.entries) {
    test('estimated grams ${entry.key} initialize the existing weight field', () async {
      final c = scope(entry.key);
      final draft = await c.read(proposalDraftProvider('weight-test').future);
      expect(draft!.weight, entry.value);
      expect(draft.weightMilli, entry.key ?? 0);
    });
  }
  test('pcs never receives kilograms; selecting kiloan loads the estimate', () async {
    final c = scope(2000, service: 'srv-004');
    expect((await c.read(proposalDraftProvider('weight-test').future))!.weight, '');
    c.read(proposalDraftProvider('weight-test').notifier).service('srv-003');
    expect(c.read(proposalDraftProvider('weight-test')).value!.weight, '2');
  });
  test('owner corrections survive a refreshed AI proposal', () async {
    final c = scope(2000);
    await c.read(proposalDraftProvider('weight-test').future);
    c.read(proposalDraftProvider('weight-test').notifier).weight('3,5');
    await c
        .read(proposalRepositoryProvider)
        .saveProposal(
          seed(3000),
        );
    c.invalidate(proposalReviewProvider('weight-test'));
    await c.read(proposalReviewProvider('weight-test').future);
    expect(c.read(proposalDraftProvider('weight-test')).value!.weight, '3,5');
  });
  test('a small explicit weight is not rounded to the minimum', () async {
    final c = scope(200);
    final draft = (await c.read(proposalDraftProvider('weight-test').future))!;
    expect(draft.weight, '0,2');
    expect(draft.weightMilli, 200);
    expect(draft.weightError, isNotNull);
    expect(
      (await c.read(proposalReviewProvider('weight-test').future))!.canApprove(draft),
      isFalse,
    );
  });
  test('an untouched draft follows a newly stated estimate on refresh', () async {
    final c = scope(null);
    await c.read(proposalDraftProvider('weight-test').future);
    final repo = c.read(proposalRepositoryProvider);
    await repo.saveProposal(
      seed(2000),
    );
    c.invalidate(proposalReviewProvider('weight-test'));
    await c.read(proposalReviewProvider('weight-test').future);
    expect(c.read(proposalDraftProvider('weight-test')).value!.weight, '2');
  });

  test('an open draft follows a new pickup address until manually edited', () async {
    final c = scope(null);
    const id = 'weight-test';
    final draft = proposalDraftProvider(id);
    final listener = c.listen(draft, (_, _) {});
    addTearDown(listener.close);
    await c.read(draft.future);
    final repo = c.read(proposalRepositoryProvider);
    await repo.saveProposal(seed(null, address: 'SDN Sriamur 01'));
    await pumpEventQueue();
    expect(c.read(draft).value!.address, 'SDN Sriamur 01');

    c.read(draft.notifier).address('Alamat yang dikonfirmasi pemilik');
    await repo.saveProposal(seed(null, address: 'H27 No. 4'));
    await pumpEventQueue();
    expect(c.read(draft).value!.address, 'Alamat yang dikonfirmasi pemilik');
  });

  test('a matching authorized device contact takes precedence over the proposal name', () async {
    final contacts = FakeContactSource(
      contacts: [const ContactItem(name: 'Ibu Sari', phone: '+62 812 3456 7890')],
    );
    final c = scope(null, contacts: contacts);
    final draft = await c.read(proposalDraftProvider('weight-test').future);
    expect(draft!.name, 'Ibu Sari');
    final queue = await c.read(antreanDataProvider.future);
    expect(queue.proposalCustomer(queue.proposals.single), 'Ibu Sari');
    expect(searchQueueProposals(queue, 'Ibu Sari'), hasLength(1));
    expect(contacts.getContactsCallCount, 0);
  });

  test('Antrean and the form use the Laurum customer for a matching phone', () async {
    final c = scope(
      null,
      contacts: FakeContactSource(
        contacts: [
          const ContactItem(name: 'Nama kontak HP', phone: '+62 812 3456 7890'),
        ],
      ),
    );
    final customers = c.read(customerRepositoryProvider);
    final ownerId = (await customers.getCustomers()).first.ownerId;
    await customers.saveCustomer(
      Customer(
        id: 'ratna-test',
        ownerId: ownerId,
        createdAt: DateTime(2026),
        name: 'Ratna',
        phone: '81234567890',
      ),
    );
    final queue = await c.read(antreanDataProvider.future);
    expect(queue.proposalCustomer(queue.proposals.single), 'Ratna');
    expect(searchQueueProposals(queue, 'Ratna'), hasLength(1));
    final draft = await c.read(proposalDraftProvider('weight-test').future);
    expect(draft!.name, 'Ratna');
  });

  test('an open draft follows the AI service until the owner chooses a service', () async {
    final c = scope(null, service: '');
    const id = 'weight-test';
    final draft = proposalDraftProvider(id);
    final listener = c.listen(draft, (_, _) {});
    addTearDown(listener.close);
    expect((await c.read(draft.future))!.serviceId, '');

    final repo = c.read(proposalRepositoryProvider);
    await repo.saveProposal(seed(2000));
    await pumpEventQueue();
    expect(c.read(draft).value!.serviceId, 'srv-003');
    expect(c.read(draft).value!.weight, '2');

    c.read(draft.notifier).service('srv-004');
    await repo.saveProposal(seed(3000));
    await pumpEventQueue();
    expect(c.read(draft).value!.serviceId, 'srv-004');
    expect(c.read(draft).value!.weight, '');
  });
}
