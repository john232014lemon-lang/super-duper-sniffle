import 'package:material_ui/material_ui.dart';

import '../data/mock_food_banks.dart';
import '../data/catalog_store.dart';
import '../data/shift_store.dart';
import 'shifts_screen.dart';
import '../data/session_store.dart';
import '../models/food_bank.dart';
import '../models/kid_badge.dart';
import 'food_bank_detail_screen.dart';
import 'food_bank_map_screen.dart';
import 'check_in_screen.dart';
import 'coordinator_screen.dart';
import 'profile_screen.dart';
import '../widgets/bushel_navigation_bar.dart';
import '../widgets/attendance_status.dart';
import 'kid_badges_screen.dart';
import 'leaderboard_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.name});

  final String name;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _session = SessionStore.instance;

  @override
  void initState() {
    super.initState();
    _session.addListener(_refresh);
    ShiftStore.instance.addListener(_refresh);
  }

  @override
  void dispose() {
    _session.removeListener(_refresh);
    ShiftStore.instance.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() => setState(() {});

  void _comingSoon(String destination) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('$destination is coming in a future update.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final catalog = CatalogScope.maybeOf(context);
    final banks = catalog?.banks ?? mockFoodBanks;
    if (_session.role == BushelRole.kid) {
      return _KidHomeScreen(name: _session.userName, onProfile: _openProfile);
    }
    return Scaffold(
      key: const ValueKey('home'),
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
                  sliver: SliverList.list(
                    children: [
                      _HomeHeader(
                        name: widget.name,
                        role: _session.role,
                        onProfile: _openProfile,
                      ),
                      if (catalog == null &&
                          _session.role == BushelRole.coordinator) ...[
                        const SizedBox(height: 14),
                        _CoordinatorNotice(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const CoordinatorScreen(),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      if (catalog == null)
                        _NextShiftCard(onCheckIn: _openCheckIn)
                      else
                        Card(
                          child: ListTile(
                            title: Text(
                              ShiftStore.instance.myShifts.isEmpty
                                  ? 'Find your next shift'
                                  : 'Your upcoming shifts',
                            ),
                            subtitle: Text(
                              '${ShiftStore.instance.myShifts.length} signed up',
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => ShiftsScreen(
                                  showMyShifts:
                                      ShiftStore.instance.myShifts.isNotEmpty,
                                ),
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 18),
                      const _ImpactStats(),
                      const Align(
                        alignment: Alignment.centerRight,
                        child: LeaderboardButton(),
                      ),
                      const SizedBox(height: 26),
                      _SectionHeader(
                        title: 'Food banks near you',
                        action: 'See map',
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const FoodBankMapScreen(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (catalog != null &&
                          (catalog.banksLoading ||
                              catalog.banksFailed ||
                              banks.isEmpty))
                        CatalogStatus(store: catalog)
                      else
                        _FoodBankGrid(banks: banks),
                      const SizedBox(height: 26),
                      if (catalog == null) ...[
                        _SectionHeader(
                          title: 'Help needed today',
                          action: 'All',
                          onPressed: () => _comingSoon('All shifts'),
                        ),
                        const SizedBox(height: 12),
                        _HelpCard(
                          title: 'Delivery drivers',
                          detail: 'Second Harvest · 2–4 PM',
                          icon: Icons.local_shipping,
                          color: const Color(0xFF2CC56A),
                          action: 'Claim',
                          onTap: () => _comingSoon('Shift signup'),
                        ),
                        const SizedBox(height: 10),
                        _HelpCard(
                          title: 'Produce sorting',
                          detail: 'Loaves & Fishes · 3–5 PM',
                          icon: Icons.eco,
                          color: const Color(0xFFFFAD17),
                          action: '3 left',
                          onTap: () => _comingSoon('Shift signup'),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: BushelNavigationBar(selectedIndex: 0, onHome: () {}),
    );
  }

  void _openCheckIn() {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const CheckInScreen()));
  }

  void _openProfile() {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const ProfileScreen()));
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.name,
    required this.role,
    required this.onProfile,
  });

  final String name;
  final BushelRole role;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.location_on, color: Color(0xFF20B85A), size: 16),
                  SizedBox(width: 4),
                  Text(
                    CatalogScope.maybeOf(context) == null
                        ? 'San Jose, CA'
                        : 'Food bank network',
                    style: TextStyle(
                      color: Color(0xFF68756D),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(text: 'Hi, '),
                    TextSpan(
                      text: name,
                      style: const TextStyle(color: Color(0xFF31C663)),
                    ),
                    const TextSpan(text: ' 🌱'),
                  ],
                ),
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                role == BushelRole.coordinator
                    ? 'Coordinator mode'
                    : 'Volunteer mode',
                style: const TextStyle(
                  color: Color(0xFF718078),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          onPressed: () {},
          tooltip: 'Notifications',
          icon: const Badge(child: Icon(Icons.notifications_outlined)),
        ),
        const SizedBox(width: 8),
        IconButton(
          onPressed: onProfile,
          tooltip: 'Open profile',
          icon: const CircleAvatar(
            radius: 23,
            backgroundColor: Color(0xFFDCF3E3),
            child: Icon(Icons.person, color: Color(0xFF126D3A)),
          ),
        ),
      ],
    );
  }
}

class _CoordinatorNotice extends StatelessWidget {
  const _CoordinatorNotice({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Color(0xFFE8F3FF),
      child: ListTile(
        onTap: onTap,
        leading: const Icon(Icons.groups, color: Color(0xFF287EB5)),
        title: const Text(
          'Coordinator mode',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        subtitle: const Text('Manage volunteer profiles and removal votes.'),
        trailing: const Icon(Icons.arrow_forward),
      ),
    );
  }
}

class _KidHomeScreen extends StatelessWidget {
  const _KidHomeScreen({required this.name, required this.onProfile});

  final String name;
  final VoidCallback onProfile;

  KidBadge? get _featured {
    final id = SessionStore.instance.featuredKidBadge;
    if (id == null) return null;
    for (final badge in kidBadges) {
      if (badge.id == id) return badge;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final featured = _featured;
    final nextShift = ShiftStore.instance.myShifts.firstOrNull;
    return Scaffold(
      key: const ValueKey('kid-home'),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              padding: const EdgeInsets.all(22),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Hi, $name! 🌈',
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'Open profile',
                      onPressed: onProfile,
                      icon: Text(
                        featured?.emoji ?? '🌱',
                        style: const TextStyle(fontSize: 25),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFC83D), Color(0xFFFF8F55)],
                    ),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'YOUR NEXT ADVENTURE',
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        nextShift?.shift.title ??
                            'Plan your next shift together',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        nextShift == null
                            ? 'Ask your parent to reserve a place in Family Center.'
                            : '${nextShift.shift.date} · ${nextShift.shift.time} · ${nextShift.shift.station}',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const _KidAttendanceCard(),
                const SizedBox(height: 24),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Text(
                          featured?.emoji ?? '🔒',
                          style: const TextStyle(fontSize: 52),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'My favorite badge',
                                style: TextStyle(fontWeight: FontWeight.w900),
                              ),
                              Text(
                                featured?.name ??
                                    'Unlock one after parent confirmation!',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Card(
                  color: Color(0xFFE5F8EC),
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Text('⭐', style: TextStyle(fontSize: 38)),
                        SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            'Your parent checks you in. Once confirmed, grow your badge garden!',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: const BushelNavigationBar(selectedIndex: 0),
    );
  }
}

class _KidAttendanceCard extends StatelessWidget {
  const _KidAttendanceCard();

  @override
  Widget build(BuildContext context) {
    final catalog = CatalogScope.maybeOf(context);
    final store = ShiftStore.instance;
    if (catalog != null && (catalog.shiftsLoading || catalog.shiftsFailed)) {
      return CatalogStatus(store: catalog, shifts: true);
    }
    if (catalog != null && (catalog.rewardsLoading || catalog.rewardsFailed)) {
      return AttendanceStatus(store: catalog, rewards: true);
    }
    final bookings = store.myShifts;
    final choices =
        catalog?.rewards
            .completed(SessionStore.instance.accountId)
            .where((entry) => entry.badgeId == null)
            .length ??
        store.demoBadgeChoices;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Shift check-in',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            if (bookings.isEmpty) ...[
              const Text('Not checked in'),
              const Text('Ask your parent to book a shift together.'),
            ],
            for (final booking in bookings)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(booking.shift.title),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      store.isCheckedIn(booking.shift)
                          ? 'Checked in'
                          : 'Not checked in',
                    ),
                    if (store.isAwaitingConfirmation(booking.shift))
                      const Text('Awaiting parent attendance confirmation'),
                  ],
                ),
                leading: Icon(
                  store.isCheckedIn(booking.shift)
                      ? Icons.check_circle
                      : Icons.hourglass_empty,
                ),
              ),
            Text(
              '${store.points} points',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              choices > 0
                  ? 'Choose $choices new badge${choices == 1 ? '' : 's'}!'
                  : 'Points and a badge choice unlock when your parent is confirmed.',
            ),
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const KidBadgesScreen(),
                ),
              ),
              child: const Text('My badge garden'),
            ),
          ],
        ),
      ),
    );
  }
}

class _NextShiftCard extends StatelessWidget {
  const _NextShiftCard({required this.onCheckIn});

  final VoidCallback onCheckIn;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF22B95C), Color(0xFF62D483)],
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(
            color: Color(0x302ABB61),
            blurRadius: 28,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0x33103822),
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              '▣  YOUR NEXT SHIFT',
              style: TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Sorting & Packing Line',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              height: 1.1,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          const Row(
            children: [
              Icon(Icons.store_outlined, color: Colors.white, size: 17),
              SizedBox(width: 6),
              Text(
                'Second Harvest Food Bank',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SAT · JUN 20',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '9:00–12:00 AM',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: onCheckIn,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                ),
                icon: const Icon(Icons.qr_code, size: 17),
                label: const Text('Check in'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ImpactStats extends StatelessWidget {
  const _ImpactStats();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: _StatCard(
            value: '1.2k',
            label: 'MEALS PACKED',
            color: Color(0xFF22B95C),
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            value: '48h',
            label: 'HOURS GIVEN',
            color: Color(0xFFF4A000),
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            value: '6',
            label: 'BANKS HELPED',
            color: Color(0xFF199ED4),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE6ECE7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 26,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF718078),
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.action,
    required this.onPressed,
  });

  final String title;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
        ),
        TextButton(onPressed: onPressed, child: Text(action)),
      ],
    );
  }
}

/// Food bank cards in centered rows: two across on phones, three when wider.
class _FoodBankGrid extends StatelessWidget {
  const _FoodBankGrid({required this.banks});

  final List<FoodBank> banks;

  @override
  Widget build(BuildContext context) {
    const gap = 12.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 560 ? 3 : 2;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Column(
          children: [
            for (var start = 0; start < banks.length; start += columns) ...[
              if (start > 0) const SizedBox(height: gap),
              // Cards in a row share the height of the tallest one.
              IntrinsicHeight(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (index, bank)
                        in banks.skip(start).take(columns).indexed) ...[
                      if (index > 0) const SizedBox(width: gap),
                      SizedBox(
                        width: width,
                        child: _FoodBankCard(
                          bank: bank,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  FoodBankDetailScreen(foodBank: bank),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _FoodBankCard extends StatelessWidget {
  const _FoodBankCard({required this.bank, required this.onTap});

  final FoodBank bank;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                bank.accent.withValues(alpha: 0.92),
                const Color(0xFF123C2B),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 164),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    children: [
                      Icon(bank.icon, color: Colors.white, size: 34),
                      const SizedBox(height: 8),
                      Text(
                        bank.shortName,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          height: 1.2,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        bank.hours,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      bank.distance,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HelpCard extends StatelessWidget {
  const _HelpCard({
    required this.title,
    required this.detail,
    required this.icon,
    required this.color,
    required this.action,
    required this.onTap,
  });

  final String title;
  final String detail;
  final IconData icon;
  final Color color;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFE4EAE5)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: Colors.white),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      detail,
                      style: const TextStyle(
                        color: Color(0xFF78867E),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  action,
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
