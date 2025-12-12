class Measurement {
  double? collar;
  double? shoulder;
  double? chest;
  double? waist;
  double? hips;
  double? sleeveLength;
  double? lengthFront;
  double? lengthBack;
  double? lengthOverall;
  double? pantsWaist;
  double? pantsHips;
  double? thigh;
  double? rise;
  double? pantsLength;
  double? knee;
  double? bottom;
  double? calf;

  Measurement({
    this.collar,
    this.shoulder,
    this.chest,
    this.waist,
    this.hips,
    this.sleeveLength,
    this.lengthFront,
    this.lengthBack,
    this.lengthOverall,
    this.pantsWaist,
    this.pantsHips,
    this.thigh,
    this.rise,
    this.pantsLength,
    this.knee,
    this.bottom,
    this.calf,
  });

  Map<String, dynamic> toJson() {
    return {
      'collar': collar,
      'shoulder': shoulder,
      'chest': chest,
      'waist': waist,
      'hips': hips,
      'sleeveLength': sleeveLength,
      'lengthFront': lengthFront,
      'lengthBack': lengthBack,
      'lengthOverall': lengthOverall,
      'pantsWaist': pantsWaist,
      'pantsHips': pantsHips,
      'thigh': thigh,
      'rise': rise,
      'pantsLength': pantsLength,
      'knee': knee,
      'bottom': bottom,
      'calf': calf,
    };
  }

  factory Measurement.fromJson(Map<String, dynamic> json) {
    return Measurement(
      collar: json['collar']?.toDouble(),
      shoulder: json['shoulder']?.toDouble(),
      chest: json['chest']?.toDouble(),
      waist: json['waist']?.toDouble(),
      hips: json['hips']?.toDouble(),
      sleeveLength: json['sleeveLength']?.toDouble(),
      lengthFront: json['lengthFront']?.toDouble(),
      lengthBack: json['lengthBack']?.toDouble(),
      lengthOverall: json['lengthOverall']?.toDouble(),
      pantsWaist: json['pantsWaist']?.toDouble(),
      pantsHips: json['pantsHips']?.toDouble(),
      thigh: json['thigh']?.toDouble(),
      rise: json['rise']?.toDouble(),
      pantsLength: json['pantsLength']?.toDouble(),
      knee: json['knee']?.toDouble(),
      bottom: json['bottom']?.toDouble(),
      calf: json['calf']?.toDouble(),
    );
  }
}