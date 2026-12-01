import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../dashboard/dashboard_screen.dart';
import '../profile/profile_screen.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final canFinance = user?.canAccessFinance ?? false;

    final tabs = <({Widget screen, NavigationDestination nav})>[
      (
        screen: const DashboardScreen(),
        nav: const NavigationDestination(
          icon: Icon(Icons.dashboard_outlined),
          selectedIcon: Icon(Icons.dashboard_rounded),
          label: 'Beranda',
        ),
      ),
      (
        screen: const _ModulePlaceholderScreen(
          title: 'Servis & Kanban',
          subtitle: 'Tahap berikutnya: Daftar Servis, Papan Kanban, Tambah Servis + DP, & Modal Proses Servis.',
          icon: Icons.build_rounded,
        ),
        nav: const NavigationDestination(
          icon: Icon(Icons.build_outlined),
          selectedIcon: Icon(Icons.build_rounded),
          label: 'Servis',
        ),
      ),
      if (canFinance)
        (
          screen: const _ModulePlaceholderScreen(
            title: 'Keuangan & Garansi',
            subtitle: 'Tahap berikutnya: Buku Kas Harian (Badge Warna), Laba Rugi (Admin), & Monitoring Garansi.',
            icon: Icons.account_balance_wallet_rounded,
          ),
          nav: const NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet_rounded),
            label: 'Keuangan',
          ),
        ),
      (
        screen: const _ModulePlaceholderScreen(
          title: 'Live Chat WhatsApp',
          subtitle: 'Tahap berikutnya: Daftar Kontak Pelanggan & Ruang Chat Manual (Human-in-the-loop).',
          icon: Icons.chat_rounded,
        ),
        nav: const NavigationDestination(
          icon: Icon(Icons.chat_outlined),
          selectedIcon: Icon(Icons.chat_rounded),
          label: 'Chat WA',
        ),
      ),
      (
        screen: const ProfileScreen(),
        nav: const NavigationDestination(
          icon: Icon(Icons.person_outline_rounded),
          selectedIcon: Icon(Icons.person_rounded),
          label: 'Profil',
        ),
      ),
    ];

    final safeIndex = _currentIndex >= tabs.length ? 0 : _currentIndex;

    return Scaffold(
      body: IndexedStack(
        index: safeIndex,
        children: tabs.map((t) => t.screen).toList(),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: safeIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: tabs.map((t) => t.nav).toList(),
      ),
    );
  }
}

class _ModulePlaceholderScreen extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _ModulePlaceholderScreen({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 56, color: theme.colorScheme.primary),
              const SizedBox(height: 16),
              Text(
                title,
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

