/// CricScore Production — Local Match Hub Screen
/// Unified interface for creating local matches and joining live matches by code.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cricscore/core/constants/app_theme.dart';
import 'package:cricscore/core/database/firestore_service.dart';
import 'package:cricscore/core/utils/match_code_generator.dart';
import 'package:cricscore/core/widgets/custom_app_bar.dart';
import 'package:cricscore/core/widgets/custom_button.dart';
import 'package:cricscore/core/widgets/custom_text_field.dart';
import 'package:cricscore/core/widgets/loading_widget.dart';
import 'package:cricscore/features/local_match/setup/teams_setup_screen.dart';
import 'package:cricscore/features/local_match/spectator/join_screen.dart';

class LocalHubScreen extends StatefulWidget {
  final int initialTabIndex;

  const LocalHubScreen({super.key, this.initialTabIndex = 0});

  @override
  State<LocalHubScreen> createState() => _LocalHubScreenState();
}

class _LocalHubScreenState extends State<LocalHubScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final FirestoreService _firestoreService = FirestoreService();

  // Create match state
  final TextEditingController _team1Controller = TextEditingController();
  final TextEditingController _team2Controller = TextEditingController();
  String _matchCode = '';
  bool _isGeneratingCode = false;
  int _selectedOvers = 20;
  final List<int> _availableOvers = [2, 5, 10, 15, 20, 50];

  // Join match state
  final TextEditingController _joinCodeController = TextEditingController();
  String? _joinCodeError;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTabIndex,
    );
    _generateCode();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _team1Controller.dispose();
    _team2Controller.dispose();
    _joinCodeController.dispose();
    super.dispose();
  }

  void _generateCode() {
    setState(() => _isGeneratingCode = true);
    Future.delayed(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      setState(() {
        _matchCode = generateMatchCode();
        _isGeneratingCode = false;
      });
    });
  }

  void _copyMatchCode() {
    if (_matchCode.isEmpty) return;
    Clipboard.setData(ClipboardData(text: _matchCode));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Match Code $_matchCode copied to clipboard!'),
        backgroundColor: AppColors.cricketGreen,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _pasteJoinCode() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null && mounted) {
      final cleaned = data!.text!.trim().replaceAll(RegExp(r'\s+'), '');
      setState(() {
        _joinCodeController.text = cleaned;
        _joinCodeError = null;
      });
    }
  }

  void _proceedToTeamSetup() {
    final team1Name = _team1Controller.text.trim();
    final team2Name = _team2Controller.text.trim();

    if (team1Name.isEmpty || team2Name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter names for both teams'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (team1Name.toLowerCase() == team2Name.toLowerCase()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Both teams cannot have the same name'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TeamsSetupScreen(
          team1Name: team1Name,
          team2Name: team2Name,
          matchCode: _matchCode,
          initialOvers: _selectedOvers,
        ),
      ),
    );
  }

  void _joinMatchByCode([String? codeToJoin]) {
    final code = (codeToJoin ?? _joinCodeController.text).trim().toUpperCase();
    if (code.length < 4) {
      setState(() {
        _joinCodeError = 'Please enter a valid match code';
      });
      return;
    }

    setState(() => _joinCodeError = null);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => JoinScreen(matchCode: code),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'Local Cricket Hub',
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(10),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: AppColors.cricketGreen,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.cricketGreen.withValues(alpha: 0.25),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: Colors.white,
              unselectedLabelColor: AppColors.textSecondary,
              labelStyle: AppTextStyles.labelMedium.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
              unselectedLabelStyle: AppTextStyles.labelMedium.copyWith(
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
              tabs: const [
                Tab(
                  icon: Icon(Icons.sports_cricket, size: 18),
                  text: 'Create Match',
                  iconMargin: EdgeInsets.only(bottom: 2),
                ),
                Tab(
                  icon: Icon(Icons.sensors, size: 18),
                  text: 'Join Match',
                  iconMargin: EdgeInsets.only(bottom: 2),
                ),
              ],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildCreateMatchTab(),
          _buildJoinMatchTab(),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // CREATE MATCH TAB
  // ---------------------------------------------------------
  Widget _buildCreateMatchTab() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Card
              Container(
                padding: const EdgeInsets.all(AppDimensions.lg),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppDimensions.radiusLg,
                  border: Border.all(color: AppColors.borderLight, width: 1),
                  boxShadow: [AppTheme.cardShadow],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceContainer,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.sports_cricket,
                                  color: AppColors.cricketGreen,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'New Local Match',
                                      style: AppTextStyles.titleMedium.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      'Live Cloud Sync Enabled',
                                      style: AppTextStyles.labelSmall.copyWith(
                                        color: AppColors.cricketGreen,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Refresh code button
                        IconButton(
                          tooltip: 'Generate New Code',
                          icon: const Icon(
                            Icons.refresh_rounded,
                            color: AppColors.textSecondary,
                            size: 20,
                          ),
                          onPressed: _generateCode,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.md),

                    // Match Code Display Box
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainer,
                        borderRadius: AppDimensions.radiusMd,
                        border: Border.all(
                          color: AppColors.cricketGreenLight.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.tag,
                            color: AppColors.cricketGreen,
                            size: 22,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'MATCH BROADCAST CODE',
                                  style: AppTextStyles.labelSmall.copyWith(
                                    fontSize: 10,
                                    letterSpacing: 1.1,
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (_isGeneratingCode)
                                  const SizedBox(
                                    height: 24,
                                    child: AppInlineLoading(size: 14),
                                  )
                                else
                                  Text(
                                    _matchCode,
                                    style: AppTextStyles.headlineSmall.copyWith(
                                      color: AppColors.cricketGreenDark,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 3,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _copyMatchCode,
                            icon: const Icon(Icons.copy, size: 16),
                            label: const Text('Copy'),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.cricketGreen,
                              backgroundColor: AppColors.surface,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                                side: BorderSide(
                                  color: AppColors.borderLight,
                                  width: 1,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppDimensions.lg),

                    // Team 1 Name
                    CustomTextField(
                      controller: _team1Controller,
                      hintText: 'e.g. Royal Strikers, Mumbai',
                      labelText: 'Team 1 (Batting 1st)',
                      prefixIcon: Icons.sports_cricket,
                      textCapitalization: TextCapitalization.words,
                    ),
                    const SizedBox(height: AppDimensions.md),

                    // Team 2 Name
                    CustomTextField(
                      controller: _team2Controller,
                      hintText: 'e.g. Super Kings, Chennai',
                      labelText: 'Team 2 (Bowling 1st)',
                      prefixIcon: Icons.shield_outlined,
                      textCapitalization: TextCapitalization.words,
                    ),
                    const SizedBox(height: AppDimensions.lg),

                    // Overs selection
                    Text(
                      'Match Format (Overs Per Side)',
                      style: AppTextStyles.labelMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _availableOvers.map((overs) {
                        final isSelected = _selectedOvers == overs;
                        return ChoiceChip(
                          label: Text('$overs Overs'),
                          selected: isSelected,
                          onSelected: (val) {
                            if (val) setState(() => _selectedOvers = overs);
                          },
                          selectedColor: AppColors.cricketGreen,
                          backgroundColor: AppColors.surfaceContainer,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : AppColors.textPrimary,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            fontSize: 13,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(
                              color: isSelected
                                  ? AppColors.cricketGreen
                                  : AppColors.borderLight,
                            ),
                          ),
                          showCheckmark: false,
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppDimensions.xl),

                    // Proceed CTA
                    PrimaryButton(
                      text: 'Proceed to Squad & Toss →',
                      onPressed: _proceedToTeamSetup,
                      icon: Icons.groups_outlined,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppDimensions.lg),

              // How It Works Card
              Container(
                padding: const EdgeInsets.all(AppDimensions.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppDimensions.radiusLg,
                  border: Border.all(color: AppColors.borderLight, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'HOW SCORING & LIVE STREAMING WORKS',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildStepRow(
                      '1',
                      'Create match and share the 6-digit match code.',
                    ),
                    _buildStepRow(
                      '2',
                      'Score ball-by-ball, extras, wickets, and overs as umpire.',
                    ),
                    _buildStepRow(
                      '3',
                      'Spectators enter the match code in the Join tab to watch in real time.',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepRow(String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 20,
            height: 20,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.surfaceContainer,
              shape: BoxShape.circle,
            ),
            child: Text(
              number,
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.cricketGreenDark,
                fontWeight: FontWeight.w800,
                fontSize: 11,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.bodyMedium.copyWith(
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // JOIN MATCH TAB
  // ---------------------------------------------------------
  Widget _buildJoinMatchTab() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Code Entry Card
              Container(
                padding: const EdgeInsets.all(AppDimensions.lg),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppDimensions.radiusLg,
                  border: Border.all(color: AppColors.borderLight, width: 1),
                  boxShadow: [AppTheme.cardShadow],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.sensors,
                            color: AppColors.cricketGreen,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Spectate Live Match',
                                style: AppTextStyles.titleMedium.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                'Watch ball-by-ball commentary & scores',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.lg),

                    // Code Input
                    CustomTextField(
                      controller: _joinCodeController,
                      hintText: 'e.g. 749201',
                      labelText: '6-Digit Match Code',
                      prefixIcon: Icons.tag,
                      keyboardType: TextInputType.text,
                      textCapitalization: TextCapitalization.characters,
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.content_paste, size: 20),
                        tooltip: 'Paste from clipboard',
                        color: AppColors.cricketGreen,
                        onPressed: _pasteJoinCode,
                      ),
                      onChanged: (val) {
                        if (_joinCodeError != null) {
                          setState(() => _joinCodeError = null);
                        }
                      },
                    ),

                    if (_joinCodeError != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        _joinCodeError!,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                    ],

                    const SizedBox(height: AppDimensions.lg),

                    PrimaryButton(
                      text: 'Watch Live Match →',
                      onPressed: () => _joinMatchByCode(),
                      icon: Icons.play_arrow_rounded,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppDimensions.xl),

              // Currently Live Community Matches Header
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.liveRed,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'LIVE LOCAL MATCHES',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.sm),

              // Stream active matches from Firestore
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: _firestoreService.watchActiveMatches(limit: 10),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.all(24),
                      child: AppInlineLoading(size: 24),
                    );
                  }

                  final docs = snapshot.data?.docs ?? [];
                  if (docs.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(AppDimensions.lg),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: AppDimensions.radiusLg,
                        border: Border.all(color: AppColors.borderLight, width: 1),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.sports_cricket,
                            size: 40,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'No matches streaming live right now',
                            style: AppTextStyles.titleMedium.copyWith(
                              fontSize: 15,
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Create a match to broadcast your local game or enter a code above.',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: () {
                              _tabController.animateTo(0);
                            },
                            icon: const Icon(Icons.add, size: 16),
                            label: const Text('Create a Match'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.cricketGreen,
                              side: const BorderSide(
                                color: AppColors.cricketGreen,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return Column(
                    children: docs.map((doc) {
                      final data = doc.data();
                      final code = data['matchCode']?.toString() ?? doc.id;
                      final team1 = Map<String, dynamic>.from(data['team1'] ?? {});
                      final team2 = Map<String, dynamic>.from(data['team2'] ?? {});
                      final t1Name = team1['name']?.toString() ?? data['team1Name']?.toString() ?? 'Team 1';
                      final t2Name = team2['name']?.toString() ?? data['team2Name']?.toString() ?? 'Team 2';
                      final currentInning = data['currentInning'] ?? 1;
                      final t1Score = team1['score'] ?? 0;
                      final t1Wickets = team1['wickets'] ?? 0;
                      final t1Overs = team1['overs'] ?? 0;
                      final t1Balls = team1['balls'] ?? 0;
                      final t2Score = team2['score'] ?? 0;
                      final t2Wickets = team2['wickets'] ?? 0;
                      final t2Overs = team2['overs'] ?? 0;
                      final t2Balls = team2['balls'] ?? 0;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(AppDimensions.md),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppDimensions.radiusLg,
                          border: Border.all(color: AppColors.borderLight, width: 1),
                          boxShadow: [AppTheme.cardShadow],
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.liveRed.withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          'LIVE',
                                          style: AppTextStyles.labelSmall.copyWith(
                                            color: AppColors.liveRed,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Code: $code',
                                        style: AppTextStyles.labelSmall.copyWith(
                                          color: AppColors.textSecondary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '$t1Name vs $t2Name',
                                    style: AppTextStyles.titleMedium.copyWith(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    currentInning == 1
                                        ? '$t1Name: $t1Score/$t1Wickets ($t1Overs.$t1Balls ov)'
                                        : '$t2Name: $t2Score/$t2Wickets ($t2Overs.$t2Balls ov) (T1: $t1Score)',
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      color: AppColors.cricketGreenDark,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () => _joinMatchByCode(code),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.cricketGreen,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                              ),
                              child: const Text('Watch'),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
