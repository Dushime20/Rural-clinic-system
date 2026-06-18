import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/dashboard_service.dart';
import '../../../../shared/widgets/feature_card.dart';
import '../../../../shared/widgets/quick_action_button.dart';
import '../../../../shared/widgets/animated_counter.dart';
import '../../../../shared/widgets/custom_drawer.dart';
import '../../../../generated/app_localizations.dart';
import '../../../../core/theme/theme_extensions.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage>
    with TickerProviderStateMixin {
  late AnimationController _headerController;
  late AnimationController _cardsController;
  late AnimationController _floatingController;

  late Animation<double> _headerAnimation;
  late Animation<double> _cardsAnimation;

  final _auth = AuthService();
  final _dashboardService = DashboardService();

  bool _statsLoading = true;
  Map<String, dynamic> _stats = {};

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _startAnimations();
  }

  void _setupAnimations() {
    _headerController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _headerAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _headerController, curve: Curves.easeOutCubic),
    );

    _cardsController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _cardsAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _cardsController, curve: Curves.easeOutCubic),
    );

    _floatingController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
  }

  void _startAnimations() {
    _headerController.forward();
    Future.delayed(const Duration(milliseconds: 300), () {
      _cardsController.forward();
    });
    _floatingController.repeat(reverse: true);
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => _statsLoading = true);
    final result = await _dashboardService.getDashboardStats();
    if (!mounted) return;
    setState(() {
      _statsLoading = false;
      if (result['success'] == true) {
        _stats = result['data'] as Map<String, dynamic>;
      }
    });
  }

  @override
  void dispose() {
    _headerController.dispose();
    _cardsController.dispose();
    _floatingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.backgroundColor,
      drawer: const CustomDrawer(),
      body: CustomScrollView(
        slivers: [
          // Custom App Bar
          _buildCustomAppBar(),

          // Main Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome Section
                  _buildWelcomeSection(),
                  const SizedBox(height: 32),

                  // Stats Cards
                  _buildStatsSection(),
                  const SizedBox(height: 32),

                  // Quick Actions
                  _buildQuickActionsSection(),
                  const SizedBox(height: 32),

                  // Main Features
                  _buildMainFeaturesSection(),
                  const SizedBox(height: 32),

                  // Recent Activity
                  _buildRecentActivitySection(),
                  const SizedBox(
                    height: 120,
                  ), // Bottom padding for FAB and navigation
                ],
              ),
            ),
          ),
        ],
      ),
      // floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Widget _buildCustomAppBar() {
    return SliverAppBar(
      expandedHeight: 120,
      floating: false,
      pinned: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: Builder(
        builder: (context) => IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(gradient: context.primaryGradient),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  // Profile Avatar
                  AnimatedBuilder(
                    animation: _headerAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _headerAnimation.value,
                        child: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(25),
                            boxShadow: AppTheme.softShadow,
                          ),
                          child: Center(
                            child: Text(
                              _auth.currentUser?.initials ?? '?',
                              style: const TextStyle(
                                color: AppTheme.primaryColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(width: 16),

                  // Greeting
                  Expanded(
                    child: AnimatedBuilder(
                      animation: _headerAnimation,
                      builder: (context, child) {
                        final l10n = AppLocalizations.of(context)!;
                        return Transform.translate(
                          offset: Offset(0, 20 * (1 - _headerAnimation.value)),
                          child: Opacity(
                            opacity: _headerAnimation.value,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _getGreeting(l10n),
                                  style: Theme.of(
                                    context,
                                  ).textTheme.bodyMedium?.copyWith(
                                    color: Colors.white.withAlpha(230),
                                  ),
                                ),
                                Text(
                                  _auth.currentUser?.fullName ?? l10n.welcome,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleLarge?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(width: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeSection() {
    final l10n = AppLocalizations.of(context)!;
    
    return AnimatedBuilder(
      animation: _cardsAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, 30 * (1 - _cardsAnimation.value)),
          child: Opacity(
            opacity: _cardsAnimation.value,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: context.primaryGradient,
                borderRadius: BorderRadius.circular(24),
                boxShadow: context.isDarkMode ? [] : AppTheme.mediumShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.psychology,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.aiDiagnosisReady,
                              style: Theme.of(
                                context,
                              ).textTheme.titleLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              l10n.yourAIAssistantReady,
                              style: Theme.of(
                                context,
                              ).textTheme.bodyMedium?.copyWith(
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => context.go('/diagnosis'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: context.adaptiveColor(
                          lightColor: Colors.white,
                          darkColor: Colors.white.withOpacity(0.95),
                        ),
                        foregroundColor: context.adaptiveColor(
                          lightColor: AppTheme.primaryColor,
                          darkColor: const Color(0xFF1E1E1E),
                        ),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      icon: const Icon(Icons.add),
                      label: Text(
                        l10n.startNewDiagnosis,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatsSection() {
    final totalPatients = _stats['totalPatients'] ?? 0;
    final totalDiagnoses = _stats['totalDiagnoses'] ?? 0;

    return AnimatedBuilder(
      animation: _cardsAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, 40 * (1 - _cardsAnimation.value)),
          child: Opacity(
            opacity: _cardsAnimation.value,
            child:
                _statsLoading
                    ? const Center(child: CircularProgressIndicator())
                    : Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            'Patients',
                            '$totalPatients',
                            Icons.people,
                            AppTheme.primaryColor,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildStatCard(
                            'Diagnoses',
                            '$totalDiagnoses',
                            Icons.psychology,
                            AppTheme.secondaryColor,
                          ),
                        ),
                      ],
                    ),
          ),
        );
      },
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: context.isDarkMode ? [] : AppTheme.softShadow,
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.chipBackground(color),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 12),
          AnimatedCounter(
            value: int.tryParse(value.replaceAll('%', '')) ?? 0,
            suffix: value.contains('%') ? '%' : '',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: context.secondaryTextColor),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsSection() {
    final l10n = AppLocalizations.of(context)!;
    
    return AnimatedBuilder(
      animation: _cardsAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, 50 * (1 - _cardsAnimation.value)),
          child: Opacity(
            opacity: _cardsAnimation.value,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.quickActions,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: QuickActionButton(
                        title: l10n.newPatient,
                        icon: Icons.person_add,
                        color: AppTheme.primaryColor,
                        onTap: () {
                          context.go('/patient/add');
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: QuickActionButton(
                        title: l10n.viewPatients,
                        icon: Icons.people,
                        color: AppTheme.secondaryColor,
                        onTap: () => context.go('/patients'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMainFeaturesSection() {
    final l10n = AppLocalizations.of(context)!;
    
    return AnimatedBuilder(
      animation: _cardsAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, 60 * (1 - _cardsAnimation.value)),
          child: Opacity(
            opacity: _cardsAnimation.value,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.mainFeatures,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.1,
                  children: [
                    FeatureCard(
                      title: l10n.aiDiagnosis,
                      description: l10n.getAIPoweredPredictions,
                      icon: Icons.psychology,
                      color: AppTheme.primaryColor,
                      onTap: () => context.go('/diagnosis'),
                    ),
                    FeatureCard(
                      title: l10n.patients,
                      description: l10n.managePatientInformation,
                      icon: Icons.folder_shared,
                      color: AppTheme.secondaryColor,
                      onTap: () => context.go('/patients'),
                    ),
                    FeatureCard(
                      title: l10n.pharmacies,
                      description: l10n.findNearbyPharmacies,
                      icon: Icons.local_pharmacy,
                      color: AppTheme.accentColor,
                      onTap: () => context.go('/pharmacies'),
                    ),
                    FeatureCard(
                      title: l10n.analytics,
                      description: l10n.viewHealthStatistics,
                      icon: Icons.analytics,
                      color: AppTheme.successColor,
                      onTap: () => context.go('/analytics'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRecentActivitySection() {
    final l10n = AppLocalizations.of(context)!;
    final recentDiagnoses = (_stats['recentDiagnoses'] as List?) ?? [];
    final recentPatients = (_stats['recentPatients'] as List?) ?? [];

    // Build activity items from real data
    final activities = <Map<String, dynamic>>[];
    for (final d in recentDiagnoses.take(2)) {
      activities.add({
        'title': l10n.diagnosisRecorded,
        'subtitle':
            d['disease'] ?? d['selectedDiagnosis']?['disease'] ?? 'Unknown',
        'time': _formatTime(d['diagnosisDate'] ?? d['createdAt'], l10n),
        'icon': Icons.psychology,
        'color': AppTheme.primaryColor,
      });
    }
    for (final p in recentPatients.take(2)) {
      activities.add({
        'title': l10n.patientAdded,
        'subtitle': '${p['firstName'] ?? ''} ${p['lastName'] ?? ''}'.trim(),
        'time': _formatTime(p['createdAt'], l10n),
        'icon': Icons.person_add,
        'color': AppTheme.secondaryColor,
      });
    }

    return AnimatedBuilder(
      animation: _cardsAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, 80 * (1 - _cardsAnimation.value)),
          child: Opacity(
            opacity: _cardsAnimation.value,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.recentActivity,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.go('/recent-activity'),
                      child: Text(l10n.viewAll),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: context.cardColor,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: context.isDarkMode ? [] : AppTheme.softShadow,
                  ),
                  child:
                      activities.isEmpty
                          ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Text(
                                l10n.noRecentActivity,
                                style: TextStyle(color: context.secondaryTextColor),
                              ),
                            ),
                          )
                          : Column(
                            children:
                                activities
                                    .asMap()
                                    .entries
                                    .map(
                                      (e) => Column(
                                        children: [
                                          if (e.key > 0) Divider(color: context.borderColor),
                                          _buildActivityItem(
                                            e.value['title'],
                                            e.value['subtitle'],
                                            e.value['time'],
                                            e.value['icon'],
                                            e.value['color'],
                                          ),
                                        ],
                                      ),
                                    )
                                    .toList(),
                          ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatTime(dynamic dateStr, AppLocalizations l10n) {
    if (dateStr == null) return '';
    try {
      final date = DateTime.parse(dateStr.toString());
      final diff = DateTime.now().difference(date);
      if (diff.inMinutes < 60) return l10n.minutesAgo(diff.inMinutes);
      if (diff.inHours < 24) return l10n.hoursAgo(diff.inHours);
      return l10n.daysAgo(diff.inDays);
    } catch (_) {
      return '';
    }
  }

  Widget _buildActivityItem(
    String title,
    String subtitle,
    String time,
    IconData icon,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: context.chipBackground(color),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: context.secondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: context.secondaryTextColor),
          ),
        ],
      ),
    );
  }

  // Widget _buildFloatingActionButton() {
  //   return AnimatedBuilder(
  //     animation: _floatingController,
  //     builder: (context, child) {
  //       return Transform.scale(
  //         scale: 1.0 + (_floatingAnimation.value * 0.05),
  //         child: FloatingActionButton.extended(
  //           onPressed: () => context.go('/diagnosis'),
  //           backgroundColor: const Color.fromARGB(255, 125, 46, 66),
  //           icon: const Icon(Icons.add),
  //           label: const Text('New Diagnosis'),
  //           elevation: 8,
  //         ),
  //       );
  //     },
  //   );
  // }

  String _getGreeting(AppLocalizations l10n) {
    final hour = DateTime.now().hour;
    if (hour < 12) return l10n.goodMorning;
    if (hour < 17) return l10n.goodAfternoon;
    return l10n.goodEvening;
  }
}
