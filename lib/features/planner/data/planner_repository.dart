import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:wanderly/features/planner/domain/itinerary.dart';

// Repository boundary enables interchangeable local and remote planners.
// ignore: one_member_abstracts
abstract interface class PlannerRepository {
  Future<Itinerary> plan(String destination, int days, String interest);
}

class DemoPlannerRepository implements PlannerRepository {
  @override
  Future<Itinerary> plan(String destination, int days, String interest) async {
    const ideas = {
      'Culture': [
        'Explore a museum or heritage district',
        'Take a guided history walk',
        'Visit an arts or craft center',
      ],
      'Nature': [
        'Find a nearby park or nature trail',
        'Plan a scenic viewpoint visit',
        'Explore a botanical garden',
      ],
      'Food': [
        'Explore a local breakfast spot',
        'Visit a food market',
        'Try a regional cooking experience',
      ],
    };
    final activities = ideas[interest]!;
    return Itinerary(
      destination,
      List.generate(
        days,
        (index) => DayPlan(
          index + 1,
          activities[index % activities.length],
          'Choose a nearby activity and allow travel time',
          'Enjoy a local meal and review tomorrow’s plans',
        ),
      ),
    );
  }
}

class ApiPlannerRepository implements PlannerRepository {
  const ApiPlannerRepository(this.url);
  final String url;
  Map<String, String> get _headers {
    const token = String.fromEnvironment('PORTFOLIO_ACCESS_TOKEN');
    return {
      'Content-Type': 'application/json',
      if (token.isNotEmpty && Uri.parse(url).scheme == 'https')
        'Authorization': 'Bearer $token',
    };
  }

  @override
  Future<Itinerary> plan(String destination, int days, String interest) async {
    final response = await http
        .post(
          Uri.parse('$url/itineraries'),
          headers: _headers,
          body: jsonEncode({
            'destination': destination,
            'days': days,
            'interest': interest,
          }),
        )
        .timeout(const Duration(seconds: 40));
    if (response.statusCode != 200) {
      throw const FormatException('Could not create itinerary');
    }
    return Itinerary.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }
}
