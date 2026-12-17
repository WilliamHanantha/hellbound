part of '../hellbound.dart';

extension _WallOfShameScreen on _HellboundState {
  Widget shameCard(String username, String pactTitle, String announcement) =>
      panel([
        Text(
          '$username Broke a Pact!',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        Text(pactTitle),
        const SizedBox(height: 12),
        Text('“$announcement”'),
      ]);

  Widget wall() {
    // RLS hanya mengirim pact milik anggota, jadi kartu ini tidak terlihat
    // oleh pengguna lain.
    final membersOnly = pacts.where((p) => p.isPrivateShame).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        title('Wall of Shame', 'Where broken promises become legends.'),
        Center(child: mascot('grin')),
        if (membersOnly.isEmpty && community.isEmpty)
          const Text('No broken promises to share.'),
        if (membersOnly.isNotEmpty) ...[
          Row(
            children: [
              const Icon(
                Icons.lock_outline,
                size: 16,
                color: HellboundColors.muted,
              ),
              const SizedBox(width: 8),
              label('PACT MEMBERS ONLY'),
            ],
          ),
          ...membersOnly.map(
            (p) => shameCard(p.responsible, p.title, p.detail),
          ),
          const Text('Only members of these pacts can see these cards.'),
          const SizedBox(height: 12),
        ],
        if (community.isNotEmpty) ...[
          label('HELLBOUND COMMUNITY'),
          ...community.map(
            (p) => shameCard(p['username'], p['title'], p['announcement']),
          ),
        ],
        const Text(
          'Community announcements appear only when every participant agreed to share them.',
        ),
      ],
    );
  }
}
