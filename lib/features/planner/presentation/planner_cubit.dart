import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderly/features/planner/data/planner_repository.dart';
import 'package:wanderly/features/planner/domain/itinerary.dart';

class PlannerState {
  const PlannerState({this.busy = false, this.plan, this.error});
  final bool busy;
  final Itinerary? plan;
  final String? error;
}

class PlannerCubit extends Cubit<PlannerState> {
  PlannerCubit(this.repository) : super(const PlannerState());
  final PlannerRepository repository;
  Future<void> buildPlan(String destination, int days, String interest) async {
    if (state.busy) return;
    emit(const PlannerState(busy: true));
    try {
      final plan = await repository.plan(destination, days, interest);
      if (!isClosed) emit(PlannerState(plan: plan));
    } on Exception {
      if (!isClosed) {
        emit(
          const PlannerState(
            error: 'Could not create your itinerary. Try again.',
          ),
        );
      }
    }
  }

  void reset() => emit(const PlannerState());
  void open(Itinerary plan) => emit(PlannerState(plan: plan));
}
