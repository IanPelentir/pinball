import 'package:cloud_firestore/cloud_firestore.dart';

/// Modelo de pontuação do jogador.
///
/// Mapeamento direto para/do Firestore document.
/// Imutável com factory constructor para parsing seguro.
class ScoreModel {
  final String? id;
  final String playerName;
  final int points;
  final DateTime timestamp;

  const ScoreModel({
    this.id,
    required this.playerName,
    required this.points,
    required this.timestamp,
  });

  /// Cria a partir de Map do Firestore.
  factory ScoreModel.fromMap(Map<String, dynamic> map, [String? docId]) {
    return ScoreModel(
      id: docId,
      playerName: map['playerName'] as String? ?? 'Anônimo',
      points: map['points'] as int? ?? 0,
      timestamp: map['timestamp'] is Timestamp
          ? (map['timestamp'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  /// Converte para Map para Firestore.
  Map<String, dynamic> toMap() {
    return {
      'playerName': playerName,
      'points': points,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }

  @override
  String toString() => 'ScoreModel($playerName, $points pts)';
}
