import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants.dart';
import '../models/score_model.dart';

/// Serviço Firestore para persistência de dados.
///
/// Gerencia a collection 'scores' com operações CRUD.
/// Ordenação por pontos (desc) para ranking.
class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Salva um score no Firestore.
  Future<void> saveScore(ScoreModel score) async {
    await _db
        .collection(AppConstants.scoresCollection)
        .add(score.toMap());
  }

  /// Retorna os top N scores ordenados por pontos (desc).
  Future<List<ScoreModel>> getTopScores({int limit = 20}) async {
    final snapshot = await _db
        .collection(AppConstants.scoresCollection)
        .orderBy('points', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs
        .map((doc) => ScoreModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  /// Retorna scores de um jogador específico.
  Future<List<ScoreModel>> getPlayerScores(String playerName) async {
    final snapshot = await _db
        .collection(AppConstants.scoresCollection)
        .where('playerName', isEqualTo: playerName)
        .orderBy('points', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => ScoreModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  /// Verifica se contém palavras-chave de bônus nos eventos.
  Future<bool> checkBonusEvent() async {
    final snapshot = await _db
        .collection(AppConstants.eventsCollection)
        .limit(5)
        .get();

    for (final doc in snapshot.docs) {
      final title = (doc.data()['title'] as String? ?? '').toLowerCase();
      for (final keyword in GameConstants.bonusKeywords) {
        if (title.contains(keyword)) {
          return true;
        }
      }
    }
    return false;
  }
}
