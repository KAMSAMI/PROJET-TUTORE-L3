import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../providers/stats_provider.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> with TickerProviderStateMixin {
  String? _selectedType = 'all';
  String? _selectedPeriod = 'all';
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late AnimationController _drawerIconController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _drawerIconController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animationController.forward();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StatsProvider>().fetchStats();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _drawerIconController.dispose();
    super.dispose();
  }

  Widget _buildStatCard({
    required String title,
    required int value,
    required IconData icon,
    required Gradient gradient,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(icon, size: 40, color: Colors.white),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'Poppins',
                    ),
                  ),
                  Text(
                    'Nombre: $value',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required BuildContext context,
    required String title,
    required String value,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: isSelected ? Colors.blue.shade700 : Colors.grey),
      title: Text(
        title,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? Colors.blue.shade700 : Colors.black,
        ),
      ),
      selected: isSelected,
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StatsProvider>();
    final clientStats = _selectedType == 'all'
        ? provider.clientStats
        : {_selectedType!: provider.clientStats[_selectedType] ?? 0};

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Statistiques',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontFamily: 'Poppins',
          ),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue.shade700, Colors.blue.shade900],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        leading: Builder(
          builder: (context) => IconButton(
            icon: AnimatedIcon(
              icon: AnimatedIcons.menu_close,
              progress: _drawerIconController,
              color: Colors.white,
            ),
            onPressed: () {
              if (Scaffold.of(context).isDrawerOpen) {
                Scaffold.of(context).closeDrawer();
                _drawerIconController.reverse();
              } else {
                Scaffold.of(context).openDrawer();
                _drawerIconController.forward();
              }
            },
          ),
        ),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue.shade700, Colors.blue.shade900],
                ),
              ),
              child: const Text(
                'Filtres',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontFamily: 'Poppins',
                ),
              ),
            ),
            _buildDrawerItem(
              context: context,
              title: 'Toutes les statistiques',
              value: 'all',
              icon: Icons.all_inclusive,
              isSelected: _selectedType == 'all',
              onTap: () {
                setState(() {
                  _selectedType = 'all';
                });
                Navigator.pop(context);
                _drawerIconController.reverse();
              },
            ),
            _buildDrawerItem(
              context: context,
              title: 'Vues des établissements',
              value: 'facility_view',
              icon: Icons.local_hospital,
              isSelected: _selectedType == 'facility_view',
              onTap: () {
                setState(() {
                  _selectedType = 'facility_view';
                });
                Navigator.pop(context);
                _drawerIconController.reverse();
              },
            ),
            _buildDrawerItem(
              context: context,
              title: 'Vues des instructions',
              value: 'first_aid_view',
              icon: Icons.healing,
              isSelected: _selectedType == 'first_aid_view',
              onTap: () {
                setState(() {
                  _selectedType = 'first_aid_view';
                });
                Navigator.pop(context);
                _drawerIconController.reverse();
              },
            ),
            // _buildDrawerItem(
            //   context: context,
            //   title: 'Alertes envoyées',
            //   value: 'alert_sent',
            //   icon: Icons.warning_amber,
            //   isSelected: _selectedType == 'alert_sent',
            //   onTap: () {
            //     setState(() {
            //       _selectedType = 'alert_sent';
            //     });
            //     Navigator.pop(context);
            //     _drawerIconController.reverse();
            //   },
            // ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: DropdownButton<String>(
                value: _selectedPeriod,
                isExpanded: true,
                items: const [
                  DropdownMenuItem(value: 'all', child: Text('Toutes les périodes')),
                  DropdownMenuItem(value: 'day', child: Text('Aujourd\'hui')),
                  DropdownMenuItem(value: 'week', child: Text('Cette semaine')),
                  DropdownMenuItem(value: 'month', child: Text('Ce mois')),
                  DropdownMenuItem(value: 'year', child: Text('Cette année')),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedPeriod = value;
                    context.read<StatsProvider>().fetchStats(period: _selectedPeriod, type: _selectedType);
                  });
                  Navigator.pop(context);
                  _drawerIconController.reverse();
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: AnimatedScale(
        scale: _fadeAnimation.value > 0.8 ? 1.0 : 1.1,
        duration: const Duration(milliseconds: 500),
        child: FloatingActionButton(
          onPressed: () => provider.fetchStats(period: _selectedPeriod, type: _selectedType),
          backgroundColor: Colors.blue.shade700,
          child: const Icon(Icons.refresh, color: Colors.white),
        ),
      ),
      body: Container(
        color: Colors.grey.shade100,
        child: provider.isLoading
            ? Center(
                child: SpinKitWave(
                  color: Colors.blue.shade700,
                  size: 50.0,
                ),
              )
            : provider.error != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          provider.error!,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.red,
                            fontFamily: 'Poppins',
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => provider.fetchStats(period: _selectedPeriod, type: _selectedType),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade700,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Réessayer'),
                        ),
                      ],
                    ),
                  )
                : SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FadeTransition(
                            opacity: _fadeAnimation,
                            child: const Text(
                              'Aperçu des interactions',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                                fontFamily: 'Poppins',
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (_selectedType == 'all') ...[
                            SizedBox(
                              height: 200,
                              child: PieChart(
                                PieChartData(
                                  sections: [
                                    PieChartSectionData(
                                      value: provider.clientStats['facility_view']?.toDouble() ?? 0,
                                      color: Colors.red.shade700,
                                      title: 'Établissements',
                                      radius: 80,
                                      titleStyle: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        fontFamily: 'Poppins',
                                      ),
                                    ),
                                    PieChartSectionData(
                                      value: provider.clientStats['first_aid_view']?.toDouble() ?? 0,
                                      color: Colors.green.shade700,
                                      title: 'Instructions',
                                      radius: 80,
                                      titleStyle: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        fontFamily: 'Poppins',
                                      ),
                                    ),
                                    // PieChartSectionData(
                                    //   value: provider.clientStats['alert_sent']?.toDouble() ?? 0,
                                    //   color: Colors.orange.shade700,
                                    //   title: 'Alertes',
                                    //   radius: 80,
                                    //   titleStyle: const TextStyle(
                                    //     fontSize: 14,
                                    //     fontWeight: FontWeight.bold,
                                    //     color: Colors.white,
                                    //     fontFamily: 'Poppins',
                                    //   ),
                                    // ),
                                  ],
                                  sectionsSpace: 2,
                                  centerSpaceRadius: 40,
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                          ],
                          ...clientStats.entries
                            .where((entry) => entry.key == 'facility_view' || entry.key == 'first_aid_view') // ✅ on garde seulement ces deux clés
                            .map((entry) {
                              return FadeTransition(
                                opacity: _fadeAnimation,
                                child: SlideTransition(
                                  position: _slideAnimation,
                                  child: _buildStatCard(
                                    title: entry.key == 'facility_view'
                                        ? 'Vues des établissements'
                                        : 'Vues des instructions',
                                    value: entry.value,
                                    icon: entry.key == 'facility_view'
                                        ? Icons.local_hospital
                                        : Icons.healing,
                                    gradient: LinearGradient(
                                      colors: entry.key == 'facility_view'
                                          ? [Colors.red.shade300, Colors.red.shade700]
                                          : [Colors.green.shade300, Colors.green.shade700],
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
      ),
    );
  }
}