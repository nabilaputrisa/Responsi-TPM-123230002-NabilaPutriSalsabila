class Spell {
  final String id;
  final String spell;
  final String use;

  Spell({required this.id, required this.spell, required this.use});

  factory Spell.fromJson(Map<String, dynamic> json) {
    return Spell(
      id: json['index']?.toString() ?? json['spell'] ?? '',
      spell: json['spell'] ?? '',
      use: json['use'] ?? '',
    );
  }
}
