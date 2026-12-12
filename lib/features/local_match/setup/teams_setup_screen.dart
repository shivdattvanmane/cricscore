/// CricScore Production — Teams Setup Screen
/// Add players and select overs before starting the match.

import 'package:flutter/material.dart';
import 'package:cricscore/core/constants/app_theme.dart';
import 'package:cricscore/core/widgets/custom_app_bar.dart';
import 'package:cricscore/core/widgets/custom_button.dart';
import 'package:cricscore/core/widgets/custom_text_field.dart';
import 'package:cricscore/features/local_match/models/match_model.dart';
import 'package:cricscore/features/local_match/scoring/umpire_screen.dart';
import 'package:cricscore/core/database/firestore_service.dart';
import 'package:cricscore/core/utils/flag_helper.dart';

class TeamsSetupScreen extends StatefulWidget {
  final String team1Name;
  final String team2Name;
  final String matchCode;
  final int initialOvers;

  const TeamsSetupScreen({
    super.key,
    required this.team1Name,
    required this.team2Name,
    required this.matchCode,
    this.initialOvers = 20,
  });

  @override
  State<TeamsSetupScreen> createState() => _TeamsSetupScreenState();
}

class _TeamsSetupScreenState extends State<TeamsSetupScreen> {
  final _playerController = TextEditingController();
  late List<TeamSetup> _teams;
  String _currentTeamName = '';
  int? _selectedOvers;
  bool _isCreating = false;
  final FirestoreService _firestoreService = FirestoreService();

  @override
  void initState() {
    super.initState();
    _teams = [
      TeamSetup(name: widget.team1Name),
      TeamSetup(name: widget.team2Name),
    ];
    _currentTeamName = widget.team1Name;
    _selectedOvers = widget.initialOvers;
  }

  @override
  void dispose() {
    _playerController.dispose();
    super.dispose();
  }

  TeamSetup get _currentTeam =>
      _teams.firstWhere((t) => t.name == _currentTeamName);

  void _switchTeam() {
    setState(() {
      _currentTeamName = _currentTeamName == widget.team1Name
          ? widget.team2Name
          : widget.team1Name;
    });
  }

  void _addPlayer() {
    final playerName = _playerController.text.trim();
    if (playerName.isEmpty) return;

    if (_currentTeam.players.length >= AppConstants.maxPlayersPerTeam) {
      _showMaxPlayersDialog();
      return;
    }

    setState(() {
      _currentTeam.players.add(playerName);
      _playerController.clear();
    });
  }

  void _removePlayer(String playerName) {
    setState(() {
      _currentTeam.players.remove(playerName);
    });
  }

  void _showMaxPlayersDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppDimensions.radiusLg,
        ),
        title: Text(
          'Maximum Players',
          style: AppTextStyles.titleMedium.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'A cricket team can have up to ${AppConstants.maxPlayersPerTeam} players.',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'OK',
              style: AppTextStyles.labelMedium.copyWith(
                color: AppColors.cricketGreen,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _createMatch() async {
    if (_selectedOvers == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select overs'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: AppDimensions.radiusMd,
          ),
        ),
      );
      return;
    }

    setState(() {
      _isCreating = true;
    });

    final t1Players = _teams
        .firstWhere((t) => t.name == widget.team1Name)
        .players;
    final t2Players = _teams
        .firstWhere((t) => t.name == widget.team2Name)
        .players;

    final result = await _firestoreService.createMatch(
      matchCode: widget.matchCode,
      team1Name: widget.team1Name,
      team2Name: widget.team2Name,
      maxOvers: _selectedOvers!,
      team1Players: t1Players,
      team2Players: t2Players,
    );

    if (!mounted) return;

    setState(() {
      _isCreating = false;
    });

    if (result.isSuccess) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => UmpireScreen(
            team1Name: widget.team1Name,
            team2Name: widget.team2Name,
            maxOvers: _selectedOvers!,
            matchCode: widget.matchCode,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to create match: ${result.error}'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: AppDimensions.radiusMd,
          ),
        ),
      );
    }
  }

  Widget _buildPlayerChip(String playerName) {
    return Chip(
      backgroundColor: AppColors.surfaceContainer,
      side: BorderSide.none,
      label: Text(
        playerName,
        style: AppTextStyles.bodyMedium.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      deleteIconColor: AppColors.textSecondary,
      onDeleted: () => _removePlayer(playerName),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'Players & Overs',
        leading: CustomBackButton(),
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 540),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Current team header
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppDimensions.radiusLg,
                  border: Border.all(color: AppColors.borderLight, width: 1),
                  boxShadow: [AppTheme.cardShadow],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        FlagHelper.buildTeamFlag(
                          teamName: _currentTeamName,
                          size: 28,
                        ),
                        const SizedBox(width: AppDimensions.sm),
                        Text(
                          _currentTeamName,
                          style: AppTextStyles.titleMedium.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    OutlinedButton.icon(
                      onPressed: _switchTeam,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        side: const BorderSide(
                          color: AppColors.cricketGreen,
                          width: 1,
                        ),
                      ),
                      icon: const Icon(
                        Icons.swap_horiz,
                        size: 16,
                      ),
                      label: Text(
                        'Switch Team',
                        style: AppTextStyles.labelMedium.copyWith(
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.lg),
              // Player input card
              Container(
                padding: const EdgeInsets.all(AppDimensions.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppDimensions.radiusLg,
                  border: Border.all(color: AppColors.borderLight, width: 1),
                  boxShadow: [AppTheme.cardShadow],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Squad for $_currentTeamName '
                      '(${_currentTeam.players.length}/'
                      '${AppConstants.maxPlayersPerTeam})',
                      style: AppTextStyles.titleMedium.copyWith(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.md),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            controller: _playerController,
                            hintText: 'Enter Player Name',
                            prefixIcon: Icons.person_outline,
                            onSubmitted: (_) => _addPlayer(),
                          ),
                        ),
                        const SizedBox(width: AppDimensions.sm),
                        PrimaryButton(
                          text: 'Add',
                          onPressed: _addPlayer,
                          width: 80,
                          height: 48,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.md),
                    if (_currentTeam.players.isEmpty)
                      Text(
                        'No players added yet (optional).',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      )
                    else
                      Wrap(
                        spacing: AppDimensions.sm,
                        runSpacing: AppDimensions.xs,
                        children: _currentTeam.players
                            .map((p) => _buildPlayerChip(p))
                            .toList(),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.lg),
              // Overs selector
              Container(
                padding: const EdgeInsets.all(AppDimensions.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppDimensions.radiusLg,
                  border: Border.all(color: AppColors.borderLight, width: 1),
                  boxShadow: [AppTheme.cardShadow],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Match Format / Overs',
                      style: AppTextStyles.titleMedium.copyWith(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.md),
                    Row(
                      children: AppConstants.availableOvers
                          .map((overs) {
                        final isSelected = _selectedOvers == overs;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 3,
                            ),
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedOvers = overs),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.cricketGreen
                                      : AppColors.surfaceVariant,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.cricketGreen
                                        : AppColors.borderLight,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      '$overs',
                                      style: AppTextStyles.titleMedium.copyWith(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: isSelected
                                            ? AppColors.textOnPrimary
                                            : AppColors.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      'ov',
                                      style: AppTextStyles.bodySmall.copyWith(
                                        color: isSelected
                                            ? AppColors.textOnPrimary
                                            .withValues(alpha: 0.8)
                                            : AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.xl),
              // Start match button
              PrimaryButton(
                text: 'Start & Score Match',
                onPressed: () {
                  _createMatch();
                },
                isLoading: _isCreating,
                icon: Icons.sports_cricket,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
