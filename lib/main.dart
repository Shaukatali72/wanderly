import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderly/features/planner/data/planner_repository.dart';
import 'package:wanderly/features/planner/domain/itinerary.dart';
import 'package:wanderly/features/planner/presentation/planner_cubit.dart';
import 'package:wanderly/features/planner/presentation/saved_trips_page.dart';

void main() {
  const url = String.fromEnvironment('WANDERLY_API_URL');
  runApp(
    WanderlyApp(
      repository: url.isEmpty
          ? DemoPlannerRepository()
          : const ApiPlannerRepository(url),
    ),
  );
}

const _ink = Color(0xff18353c);
const _sand = Color(0xfffaf7f4);
const _teal = Color(0xff1255a5);

class WanderlyApp extends StatelessWidget {
  const WanderlyApp({required this.repository, super.key});
  final PlannerRepository repository;
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => PlannerCubit(repository),
    child: MaterialApp(
      title: 'Wanderly',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: _sand,
        colorScheme: ColorScheme.fromSeed(seedColor: _teal, surface: _sand),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: const _Planner(),
    ),
  );
}

class _Planner extends StatefulWidget {
  const _Planner();
  @override
  State<_Planner> createState() => _PlannerState();
}

class _PlannerState extends State<_Planner> {
  final _controller = TextEditingController();
  final _form = GlobalKey<FormState>();
  final _saved = <Itinerary>[];
  int _days = 3;
  String _interest = 'Culture';
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openSaved() async {
    final cubit = context.read<PlannerCubit>();
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => SavedTripsPage(
          trips: List.unmodifiable(_saved),
          onOpen: cubit.open,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: BlocBuilder<PlannerCubit, PlannerState>(
        builder: (context, state) {
          if (state.plan case final plan?) {
            return _ItineraryView(
              plan: plan,
              saved: _saved.contains(plan),
              onSave: () => setState(() {
                if (!_saved.contains(plan)) _saved.add(plan);
              }),
              onSaved: _openSaved,
            );
          }
          return Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Row(
                  children: [
                    const Icon(Icons.explore_rounded, color: _teal, size: 32),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'wanderly.',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: _ink,
                            ),
                      ),
                    ),
                  ],
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: _openSaved,
                    icon: const Icon(Icons.bookmark_outline),
                    label: const Text('Saved trips'),
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: _teal,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.landscape_outlined,
                        color: Colors.white,
                        size: 42,
                      ),
                      SizedBox(height: 22),
                      Text(
                        'Somewhere new awaits.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                        ),
                      ),
                      SizedBox(height: 14),
                      Text(
                        'Shape your next adventure around the things you love.',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  'Plan your escape',
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold, color: _ink),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('destination'),
                  controller: _controller,
                  maxLength: 100,
                  decoration: const InputDecoration(
                    labelText: 'Destination',
                    hintText: 'e.g. Jaipur',
                    prefixIcon: Icon(Icons.place_outlined),
                    counterText: '',
                  ),
                  validator: (value) => (value ?? '').trim().isEmpty
                      ? 'Enter a destination'
                      : null,
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Trip length',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'Fewer days',
                      onPressed: _days > 1
                          ? () => setState(() => _days--)
                          : null,
                      icon: const Icon(Icons.remove),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text('$_days days'),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'More days',
                      onPressed: _days < 7
                          ? () => setState(() => _days++)
                          : null,
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'What do you enjoy?',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final item in ['Culture', 'Nature', 'Food'])
                      ChoiceChip(
                        label: Text(item),
                        selected: _interest == item,
                        onSelected: (selected) {
                          if (selected) setState(() => _interest = item);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                if (state.error != null) Text(state.error!),
                FilledButton.icon(
                  onPressed: state.busy
                      ? null
                      : () async {
                          if (_form.currentState!.validate()) {
                            await context.read<PlannerCubit>().buildPlan(
                              _controller.text.trim(),
                              _days,
                              _interest,
                            );
                          }
                        },
                  icon: const Icon(Icons.auto_awesome_outlined),
                  label: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Text(state.busy ? 'Building…' : 'Build itinerary'),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Draft ideas, not verified bookings. A configured backend may use AI; do not enter private details.',
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
}

class _ItineraryView extends StatelessWidget {
  const _ItineraryView({
    required this.plan,
    required this.saved,
    required this.onSave,
    required this.onSaved,
  });
  final Itinerary plan;
  final bool saved;
  final VoidCallback onSave;
  final VoidCallback onSaved;
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: context.read<PlannerCubit>().reset,
          icon: const Icon(Icons.arrow_back),
          label: const Text('New trip'),
        ),
      ),
      const SizedBox(height: 18),
      Text(
        plan.destination,
        style: Theme.of(context).textTheme.displaySmall
            ?.copyWith(color: _ink, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 8),
      Text(
        '${plan.days.length} days · ${plan.mode == 'live' ? 'AI draft' : 'Template draft'}',
        style: const TextStyle(color: _teal, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        children: [
          FilledButton.icon(
            onPressed: saved ? null : onSave,
            icon: Icon(saved ? Icons.bookmark : Icons.bookmark_outline),
            label: Text(saved ? 'Saved' : 'Save trip'),
          ),
          OutlinedButton.icon(
            onPressed: onSaved,
            icon: const Icon(Icons.folder_open),
            label: const Text('Saved trips'),
          ),
        ],
      ),
      const Text(
        'A flexible starting point. Confirm venues, opening hours and transit independently.',
      ),
      const SizedBox(height: 24),
      for (final day in plan.days)
        Card(
          elevation: 0,
          color: Colors.white,
          margin: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Day ${day.day}',
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold, color: _teal),
                ),
                const SizedBox(height: 12),
                _Activity(
                  icon: Icons.wb_sunny_outlined,
                  time: 'Morning',
                  description: day.morning,
                ),
                _Activity(
                  icon: Icons.wb_cloudy_outlined,
                  time: 'Afternoon',
                  description: day.afternoon,
                ),
                _Activity(
                  icon: Icons.nights_stay_outlined,
                  time: 'Evening',
                  description: day.evening,
                ),
              ],
            ),
          ),
        ),
    ],
  );
}

class _Activity extends StatelessWidget {
  const _Activity({
    required this.icon,
    required this.time,
    required this.description,
  });
  final IconData icon;
  final String time;
  final String description;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: _teal),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(time, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(description),
            ],
          ),
        ),
      ],
    ),
  );
}
