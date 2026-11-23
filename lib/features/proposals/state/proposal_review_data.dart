import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laurum/core/domain/customer.dart';
import 'package:laurum/core/domain/domain_enums.dart';
import 'package:laurum/core/domain/proposal.dart';
import 'package:laurum/core/domain/service_item.dart';
import 'package:laurum/core/services/repository_providers.dart';
import 'package:laurum/core/services/service_providers.dart';
import 'package:laurum/features/proposals/state/proposal_draft.dart';

class ProposalReview {
  const ProposalReview(this.proposal, this.customer, this.services, {this.deviceContactName});
  final Proposal proposal;
  final Customer? customer;
  final List<ServiceItem> services;
  final String? deviceContactName;
  String get suggestedName => deviceContactName ?? customer?.name ?? proposal.customerName;
  bool canApprove(ProposalDraft draft) =>
      proposal.cancelRequested ||
      draft.valid &&
          services.any(
            (s) =>
                s.id == draft.serviceId &&
                s.isActive &&
                (s.kind != ServiceKind.kiloan || draft.weightError == null),
          ) &&
          (customer != null || draft.phoneValid);
}

String proposalPhoneKey(String value) =>
    value.replaceAll(RegExp(r'\D'), '').replaceFirst(RegExp('^62'), '0');

final proposalReviewProvider = FutureProvider.family<ProposalReview?, String>((ref, id) async {
  final proposals = ref.watch(proposalRepositoryProvider);
  final customers = ref.watch(customerRepositoryProvider);
  final services = ref.watch(serviceRepositoryProvider);
  final contacts = ref.watch(contactSourceProvider);
  final initial = Completer<Proposal?>();
  final subscription = proposals
      .watchProposalById(id)
      .listen(
        (proposal) {
          if (initial.isCompleted) {
            ref.invalidateSelf();
          } else {
            initial.complete(proposal);
          }
        },
        onError: (Object error, StackTrace stack) {
          if (initial.isCompleted) {
            ref.invalidateSelf();
          } else {
            initial.completeError(error, stack);
          }
        },
      );
  ref.onDispose(() => unawaited(subscription.cancel()));
  final proposal = await initial.future;
  if (proposal == null) return null;
  var customer = proposal.customerId == null
      ? null
      : await customers.getCustomerById(proposal.customerId!);
  if (customer == null && proposal.phone.isNotEmpty) {
    customer = (await customers.getCustomers())
        .where((c) => proposalPhoneKey(c.phone) == proposalPhoneKey(proposal.phone))
        .firstOrNull;
  }
  final all = await services.getServices();
  final phone = proposalPhoneKey(proposal.phone);
  final deviceContact = phone.isEmpty
      ? null
      : (await contacts.getAuthorizedContacts())
            .where((c) => proposalPhoneKey(c.phone) == phone)
            .firstOrNull;
  return ProposalReview(proposal, customer, [
    ...all.where((s) => s.id == proposal.serviceId),
    ...all.where((s) => s.id != proposal.serviceId),
  ], deviceContactName: deviceContact?.name);
});
