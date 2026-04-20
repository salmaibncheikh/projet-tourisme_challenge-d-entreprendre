import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/app_models.dart';
import '../../../core/providers/app_controller.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/common_widgets.dart';

class PlannerPage extends ConsumerStatefulWidget {
  const PlannerPage({super.key});

  @override
  ConsumerState<PlannerPage> createState() => _PlannerPageState();
}

class _PlannerPageState extends ConsumerState<PlannerPage> {
  DateTime _startDate = DateTime.now().add(const Duration(days: 14));
  DateTime _endDate = DateTime.now().add(const Duration(days: 17));
  int _travelers = 2;
  double _budget = 1600;
  TravelStyle _travelStyle = TravelStyle.couple;
  TravelTheme _travelTheme = TravelTheme.heritage;
  int _activityLevel = 3;
  final Set<String> _preferredGovernorates = {};
  bool _generating = false;

  Future<void> _pickDate({
    required bool isStart,
  }) async {
    final initial = isStart ? _startDate : _endDate;
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 730)),
      initialDate: initial,
    );
    if (picked == null) {
      return;
    }
    setState(() {
      if (isStart) {
        _startDate = picked;
        if (_endDate.isBefore(_startDate)) {
          _endDate = _startDate.add(const Duration(days: 2));
        }
      } else {
        _endDate = picked.isBefore(_startDate)
            ? _startDate.add(const Duration(days: 1))
            : picked;
      }
    });
  }

  Future<void> _generate() async {
    if (_endDate.isBefore(_startDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('End date must be after the start date.')),
      );
      return;
    }

    setState(() => _generating = true);
    try {
      final itinerary = await ref.read(appControllerProvider.notifier).createItinerary(
            PlannerRequest(
              startDate: _startDate,
              endDate: _endDate,
              travelersCount: _travelers,
              budget: _budget,
              travelStyle: _travelStyle,
              theme: _travelTheme,
              preferredGovernorateIds: _preferredGovernorates.toList(),
              activityLevel: _activityLevel,
            ),
          );
      if (!mounted) {
        return;
      }
      context.push('/itinerary/${itinerary.id}');
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) {
        setState(() => _generating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appControllerProvider);
    final governorates = state.governorates;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SectionHeader(
            title: 'Create my dream stay',
            subtitle:
                'Set your timing, style, and priorities to generate a rules-based Tunisia itinerary.',
          ),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Trip snapshot', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      InfoPill(
                        icon: Icons.calendar_today_rounded,
                        label:
                            '${formatShortDate(_startDate)} - ${formatShortDate(_endDate)}',
                      ),
                      InfoPill(
                        icon: Icons.group_rounded,
                        label: '$_travelers travelers',
                      ),
                      InfoPill(
                        icon: Icons.payments_rounded,
                        label: formatCurrency(_budget),
                      ),
                      InfoPill(
                        icon: iconForTravelTheme(_travelTheme),
                        label: _travelTheme.label,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Travel dates', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _pickDate(isStart: true),
                          child: Text('Start: ${formatShortDate(_startDate)}'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _pickDate(isStart: false),
                          child: Text('End: ${formatShortDate(_endDate)}'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text('Travelers', style: Theme.of(context).textTheme.titleLarge),
                  Slider(
                    value: _travelers.toDouble(),
                    min: 1,
                    max: 8,
                    divisions: 7,
                    label: '$_travelers',
                    onChanged: (value) => setState(() => _travelers = value.round()),
                  ),
                  const SizedBox(height: 8),
                  Text('Budget', style: Theme.of(context).textTheme.titleLarge),
                  Slider(
                    value: _budget,
                    min: 400,
                    max: 5000,
                    divisions: 23,
                    label: formatCurrency(_budget),
                    onChanged: (value) => setState(() => _budget = value),
                  ),
                  const SizedBox(height: 8),
                  Text('Travel style', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 10),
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
                  const SizedBox(height: 18),
                  Text('Travel theme', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: TravelTheme.values
                        .map(
                          (theme) => ChoiceChip(
                            selected: _travelTheme == theme,
                            avatar: Icon(
                              iconForTravelTheme(theme),
                              size: 18,
                              color: _travelTheme == theme ? Colors.white : null,
                            ),
                            label: Text(theme.label),
                            onSelected: (_) => setState(() => _travelTheme = theme),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Preferred governorates',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: governorates
                        .map(
                          (governorate) => FilterChip(
                            selected: _preferredGovernorates.contains(governorate.id),
                            label: Text(governorate.name),
                            onSelected: (value) {
                              setState(() {
                                if (value) {
                                  _preferredGovernorates.add(governorate.id);
                                } else {
                                  _preferredGovernorates.remove(governorate.id);
                                }
                              });
                            },
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Activity level',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Slider(
                    value: _activityLevel.toDouble(),
                    min: 1,
                    max: 5,
                    divisions: 4,
                    label: _activityLevel.toString(),
                    onChanged: (value) {
                      setState(() => _activityLevel = value.round());
                    },
                  ),
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: _generating ? null : _generate,
                    child: Text(_generating ? 'Generating itinerary...' : 'Generate trip plan'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
