part of '../hellbound.dart';

extension _PactDetailScreen on _HellboundState {
  Widget detail() {
    final p = selected!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        title('The Sacred Pact'),
        panel([
          Text(p.title, style: Theme.of(context).textTheme.titleLarge),
          label(p.status.toUpperCase()),
          Text(p.description),
        ]),
        panel([
          Text(
            'Responsible   ${p.responsible}\n\nVerifier   ${p.verifier}\n\nWitnesses   ${p.witnesses.join(', ')}\n\nDeadline   ${date(p.deadline)}\n\nRequired evidence   ${p.evidenceType}: ${p.proof}\n\nConsequence   ${p.consequence}',
          ),
          const Divider(),
          Text(p.detail),
          if (p.consequence == 'Private Shame Card')
            Text('Approved audience: ${p.audience}'),
        ]),
        label('ACTIVITY'),
        ...p.activity.map(
          (a) => ListTile(
            leading: const Icon(
              Icons.check_circle_outline,
              color: HellboundColors.accent,
            ),
            title: Text(a),
          ),
        ),
        if (p.status == 'Awaiting Acceptance') ...[
          Text(
            'Accepted: ${p.acceptedBy.length} / ${p.memberIds.length} participants',
          ),
          if (p.memberIds.contains(uid) && !p.acceptedBy.contains(uid))
            button(
              p.consequence == 'Purgatory Tape' && uid == p.verifierId
                  ? 'Submit Video & Accept'
                  : 'Accept Pact',
              acceptPact,
            ),
          if (p.memberIds.contains(uid) && !p.acceptedBy.contains(uid))
            button('Decline', () => updateStatus('Declined'), secondary: true),
          if (p.status == 'Awaiting Acceptance' && p.creatorId == uid) ...[
            button('Edit Pact', () => create(original: p), secondary: true),
            button('Delete Pact', () => confirmDeletePact(p)),
          ],
        ],
        if (p.status == 'Active' && uid == p.responsibleId)
          button('Submit Evidence', () {
            evidence.text = p.evidence;
            pendingPhoto = p.photo;
            go('evidence');
          }),
        if (p.status == 'Under Verification' && uid == p.verifierId)
          button('Review Evidence', () => go('review')),
        if (p.notes.isNotEmpty) panel([label('REVIEW NOTES'), Text(p.notes)]),
      ],
    );
  }

  Future<void> confirmDeletePact(Pact pact) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Pact?'),
        content: Text(
          '“${pact.title}” will move to History and its invitations will be canceled.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete Pact'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    await perform(() async {
      await repository.delete(pact);

      if (!mounted) return;

      refresh(() {
        pact.status = 'Deleted';
        alerts.removeWhere((alert) => alert['pact_id'] == pact.id);
        selected = null;
        filter = 'History';
        page = 'pacts';
      });

      await load();
    });
  }
}
