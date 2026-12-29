class DayPlan {
  const DayPlan(this.day, this.morning, this.afternoon, this.evening);
  factory DayPlan.fromJson(Map<String, dynamic> json) => DayPlan(
    json['day'] as int,
    json['morning'] as String,
    json['afternoon'] as String,
    json['evening'] as String,
  );
  final int day;
  final String morning;
  final String afternoon;
  final String evening;
}

class Itinerary {
  const Itinerary(this.destination, this.days, {this.mode = 'template'});
  factory Itinerary.fromJson(Map<String, dynamic> json) => Itinerary(
    json['destination'] as String,
    (json['days'] as List<dynamic>)
        .map((item) => DayPlan.fromJson(item as Map<String, dynamic>))
        .toList(),
    mode: json['mode'] as String? ?? 'template',
  );
  final String mode;
  final String destination;
  final List<DayPlan> days;
}
