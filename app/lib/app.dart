import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'data/kho.dart';
import 'features/giao_dich/giao_dich_form.dart';
import 'features/giao_dich/giao_dich_screen.dart';
import 'features/ke_hoach/ke_hoach_screen.dart';
import 'features/no/no_screen.dart';
import 'features/tai_san/tai_san_screen.dart';
import 'features/phan_tich/phan_tich_screen.dart';
import 'features/tong_quan/tong_quan_screen.dart';
import 'l10n/gen/app_localizations.dart';
import 'state/app_state.dart';
import 'thong_tin_app.dart';

class MoneyTrackerApp extends StatelessWidget {
  final Kho kho;
  const MoneyTrackerApp({super.key, required this.kho});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState(kho)..khoiDong(),
      child: Consumer<AppState>(
        builder: (context, state, _) => MaterialApp(
          title: tenApp,
          debugShowCheckedModeBanner: false,
          locale: Locale(state.ngonNgu),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            ...AppLocalizations.localizationsDelegates,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          themeMode: ThemeMode.system,
          theme: ThemeData(colorSchemeSeed: const Color(0xFF00796B), useMaterial3: true),
          darkTheme: ThemeData(
            colorSchemeSeed: const Color(0xFF00796B),
            brightness: Brightness.dark,
            useMaterial3: true,
          ),
          home: const KhungChinh(),
        ),
      ),
    );
  }
}

class KhungChinh extends StatefulWidget {
  const KhungChinh({super.key});

  @override
  State<KhungChinh> createState() => _KhungChinhState();
}

class _KhungChinhState extends State<KhungChinh> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final daTai = context.select<AppState, bool>((s) => s.daTai);
    if (!daTai) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final t = AppLocalizations.of(context);
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: const [
          TongQuanScreen(),
          GiaoDichScreen(),
          NoScreen(),
          TaiSanScreen(),
          KeHoachScreen(),
          PhanTichScreen(),
        ],
      ),
      floatingActionButton: _tab <= 1
          ? FloatingActionButton(
              heroTag: null,
              tooltip: t.addTransactionTooltip,
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GiaoDichForm())),
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.dashboard_outlined),
            selectedIcon: const Icon(Icons.dashboard),
            label: t.navOverview,
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: const Icon(Icons.receipt_long),
            label: t.navTransactions,
          ),
          NavigationDestination(
            icon: const Icon(Icons.handshake_outlined),
            selectedIcon: const Icon(Icons.handshake),
            label: t.navDebt,
          ),
          NavigationDestination(
            icon: const Icon(Icons.account_balance_outlined),
            selectedIcon: const Icon(Icons.account_balance),
            label: t.navAssets,
          ),
          NavigationDestination(
            icon: const Icon(Icons.event_note_outlined),
            selectedIcon: const Icon(Icons.event_note),
            label: t.navPlan,
          ),
          NavigationDestination(
            icon: const Icon(Icons.insights_outlined),
            selectedIcon: const Icon(Icons.insights),
            label: t.navAnalysis,
          ),
        ],
      ),
    );
  }
}
