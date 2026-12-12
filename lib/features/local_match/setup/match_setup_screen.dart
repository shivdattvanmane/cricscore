/// CricScore Production — Match Setup Screen
/// Create a new local match: enter team names and generate match code.

import 'package:flutter/material.dart';
import 'package:cricscore/core/constants/app_theme.dart';
import 'package:cricscore/core/utils/match_code_generator.dart';
import 'package:cricscore/core/widgets/custom_app_bar.dart';
import 'package:cricscore/core/widgets/custom_button.dart';
import 'package:cricscore/core/widgets/custom_text_field.dart';
import 'package:cricscore/core/widgets/loading_widget.dart';
import 'package:cricscore/features/local_match/setup/teams_setup_screen.dart';

class MatchSetupScreen extends StatefulWidget {
  const MatchSetupScreen({super.key});

  @override
  State<MatchSetupScreen> createState() => _MatchSetupScreenState();
}

class _MatchSetupScreenState extends State<MatchSetupScreen> {
  final _team1Controller = TextEditingController();
  final _team2Controller = TextEditingController();
  String _matchCode = '';
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _generateCode();
  }

  @override
  void dispose() {
    _team1Controller.dispose();
    _team2Controller.dispose();
    super.dispose();
  }

  void _generateCode() {
    setState(() {
      _isGenerating = true;
    });
    // Small delay to show loading, then generate
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      setState(() {
        _matchCode = generateMatchCode();
        _isGenerating = false;
      });
    });
  }

  void _proceedToTeams() {
    final team1Name = _team1Controller.text.trim();
    final team2Name = _team2Controller.text.trim();

    if (team1Name.isEmpty || team2Name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter names for both teams'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: AppDimensions.radiusMd,
          ),
        ),
      );
      return;
    }

    if (team1Name.toLowerCase() == team2Name.toLowerCase()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Both teams cannot have the same name'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: AppDimensions.radiusMd,
          ),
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
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'Create Match',
        leading: CustomBackButton(),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 480),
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
                // Match code badge
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 24,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainer,
                      borderRadius: AppDimensions.radiusMd,
                      border: Border.all(
                        color: AppColors.cricketGreenLight
                            .withValues(alpha: 0.4),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.pin,
                          color: AppColors.cricketGreen,
                          size: 20,
                        ),
                        const SizedBox(width: AppDimensions.sm),
                        Text(
                          'Match Code: $_matchCode',
                          style: AppTextStyles.titleMedium.copyWith(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.cricketGreenDark,
                            letterSpacing: 1.2,
                          ),
                        ),
                        if (_isGenerating) ...[
                          const SizedBox(width: AppDimensions.sm),
                          AppInlineLoading(size: 16),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppDimensions.xl),
                // Section title
                Text(
                  'Team Details',
                  style: AppTextStyles.titleMedium.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppDimensions.md),
                // Team 1
                CustomTextField(
                  controller: _team1Controller,
                  hintText: 'e.g. India, Mumbai Indians',
                  labelText: 'Team 1 Name',
                  prefixIcon: Icons.sports_cricket,
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: AppDimensions.lg),
                // Team 2
                CustomTextField(
                  controller: _team2Controller,
                  hintText: 'e.g. Australia, Chennai Super Kings',
                  labelText: 'Team 2 Name',
                  prefixIcon: Icons.sports_cricket,
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: AppDimensions.xl),
                // Proceed button
                PrimaryButton(
                  text: 'Proceed to Squad & Overs',
                  onPressed: _proceedToTeams,
                  icon: Icons.arrow_forward_ios,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
