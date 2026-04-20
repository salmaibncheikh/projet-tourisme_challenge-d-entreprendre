import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/app_models.dart';
import '../../../core/providers/app_controller.dart';
import '../../../shared/widgets/common_widgets.dart';
import '../../../theme/app_theme.dart';

class InterestsPage extends ConsumerStatefulWidget {
  const InterestsPage({super.key});

  @override
  ConsumerState<InterestsPage> createState() => _InterestsPageState();
}

class _InterestsPageState extends ConsumerState<InterestsPage> {
  final Set<TravelTheme> _selectedThemes = {};
  final Set<String> _selectedGovernorates = {};
  TravelStyle _travelStyle = TravelStyle.solo;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(appControllerProvider).currentUser;
    if (user != null) {
      _selectedThemes.addAll(user.interests);
      _selectedGovernorates.addAll(user.preferredGovernorateIds);
      _travelStyle = user.travelStyle ?? TravelStyle.solo;
    }
  }

  Future<void> _saveProfile() async {
    if (_selectedThemes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pick at least one interest.')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await ref.read(appControllerProvider.notifier).completeVisitorProfile(
            interests: _selectedThemes.toList(),
            travelStyle: _travelStyle,
            preferredGovernorateIds: _selectedGovernorates.toList(),
          );
      if (!mounted) {
        return;
      }
      context.go('/home');
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(appControllerProvider);
    final user = appState.currentUser;
    final governorates = appState.governorates;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Complete your interests')),
        body: const Padding(
          padding: EdgeInsets.all(20),
          child: EmptyStateView(
            title: 'No active account',
            message:
                'Create an account first so we can save your visitor profile and personalize the app.',
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose your interests'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Personalize your journey',
                      style: Theme.of(context).textTheme.displayMedium?.copyWith(
                            fontSize: 32,
                            color: AppColors.mediterraneanBlue,
                          ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'These choices are saved right after sign-up so HKEYETNA can tailor the content on your home feed, explore pages, trip planner, and booking suggestions.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const SectionHeader(
              title: 'Travel interests',
              subtitle: 'Choose what you want to see more of first.',
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: TravelTheme.values.map((theme) {
                final selected = _selectedThemes.contains(theme);
                return ChoiceChip(
                  selected: selected,
                  avatar: Icon(
                    iconForTravelTheme(theme),
                    size: 18,
                    color: selected ? Colors.white : colorForTravelTheme(theme),
                  ),
                  label: Text(theme.label),
                  selectedColor: colorForTravelTheme(theme),
                  labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: selected ? Colors.white : AppColors.deepBlue,
                        fontWeight: FontWeight.w700,
                      ),
                  onSelected: (value) {
                    setState(() {
                      if (value) {
                        _selectedThemes.add(theme);
                      } else {
                        _selectedThemes.remove(theme);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            const SectionHeader(
              title: 'Travel style',
              subtitle: 'We use this to rebalance recommendations and itinerary pacing.',
            ),
            const SizedBox(height: 14),
            SegmentedButton<TravelStyle>(
              segments: TravelStyle.values
                  .map(
                    (style) => ButtonSegment<TravelStyle>(
                      value: style,
                      label: Text(style.label),
                    ),
                  )
                  .toList(),
              selected: {_travelStyle},
              onSelectionChanged: (selection) {
                setState(() => _travelStyle = selection.first);
              },
            ),
            const SizedBox(height: 24),
            const SectionHeader(
              title: 'Preferred governorates',
              subtitle: 'Optional, but helpful if you already know where you want to start.',
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: governorates.map((governorate) {
                final selected = _selectedGovernorates.contains(governorate.id);
                return FilterChip(
                  selected: selected,
                  label: Text(governorate.name),
                  onSelected: (value) {
                    setState(() {
                      if (value) {
                        _selectedGovernorates.add(governorate.id);
                      } else {
                        _selectedGovernorates.remove(governorate.id);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 26),
            FilledButton(
              onPressed: _saving ? null : _saveProfile,
              child: Text(_saving ? 'Saving profile...' : 'Save and continue'),
            ),
          ],
        ),
      ),
    );
  }
}
