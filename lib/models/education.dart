import 'package:json_annotation/json_annotation.dart';

part 'education.g.dart';

/// Entri pendidikan yang digunakan oleh API portofolio.
@JsonSerializable(fieldRename: FieldRename.snake)
class Education {
  const Education({
    required this.institusi,
    required this.program,
    required this.description,
    required this.startedYear,
    this.endedYear,
    this.thumbnail = '',
    this.id,
  });

  factory Education.fromJson(Map<String, dynamic> json) =>
      _$EducationFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;
  final String institusi;
  final String program;
  final String description;
  final int startedYear;
  final int? endedYear;

  @JsonKey(defaultValue: '')
  final String thumbnail;

  Map<String, dynamic> toJson() => _$EducationToJson(this);
}
