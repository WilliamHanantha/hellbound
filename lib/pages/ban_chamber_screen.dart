part of '../hellbound.dart';

extension _BanChamberScreen on _HellboundState {
  Widget ban() {
    // Hanya ban milik pengguna sendiri, bukan anggota pact lain.
    final banned = pacts
        .where((p) => p.responsibleId == uid && p.isBanned)
        .toList();
    return Column(
      children: [
        title('Ban Chamber', 'No doomscrolling for you, mortal.'),
        mascot('happy'),
        if (banned.isEmpty) const Text('Your apps are safe. For now.'),
        ...banned.map(banPanel),
      ],
    );
  }
}
