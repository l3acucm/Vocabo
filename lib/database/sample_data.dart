import 'database_helper.dart';
import '../models/folder.dart';
import '../models/flashcard_set.dart';
import '../models/flashcard.dart';

class SampleData {
  static final DatabaseHelper _dbHelper = DatabaseHelper();

  static Future<void> populateDatabase() async {
    final folders = await _dbHelper.getFolders();
    if (folders.isNotEmpty) {
      return;
    }

    final languageFolder = Folder(
      name: 'Languages',
      description: 'Foreign language vocabulary',
    );
    final languageFolderId = await _dbHelper.insertFolder(languageFolder);

    final scienceFolder = Folder(
      name: 'Science',
      description: 'Science terminology and concepts',
    );
    final scienceFolderId = await _dbHelper.insertFolder(scienceFolder);

    final spanishSet = FlashcardSet(
      name: 'Spanish Vocabulary',
      description: 'Basic Spanish words',
      folderId: languageFolderId,
    );
    final spanishSetId = await _dbHelper.insertFlashcardSet(spanishSet);

    final frenchSet = FlashcardSet(
      name: 'French Basics',
      description: 'Essential French vocabulary',
      folderId: languageFolderId,
    );
    final frenchSetId = await _dbHelper.insertFlashcardSet(frenchSet);

    final biologySet = FlashcardSet(
      name: 'Biology Terms',
      description: 'High school biology vocabulary',
      folderId: scienceFolderId,
    );
    final biologySetId = await _dbHelper.insertFlashcardSet(biologySet);

    final spanishCards = [
      {'term': 'Hola', 'definition': 'Hello'},
      {'term': 'Gracias', 'definition': 'Thank you'},
      {'term': 'Por favor', 'definition': 'Please'},
      {'term': 'Adiós', 'definition': 'Goodbye'},
      {'term': 'Agua', 'definition': 'Water'},
      {'term': 'Casa', 'definition': 'House'},
      {'term': 'Perro', 'definition': 'Dog'},
      {'term': 'Gato', 'definition': 'Cat'},
      {'term': 'Libro', 'definition': 'Book'},
      {'term': 'Mesa', 'definition': 'Table'},
      {'term': 'Silla', 'definition': 'Chair'},
      {'term': 'Ventana', 'definition': 'Window'},
      {'term': 'Puerta', 'definition': 'Door'},
      {'term': 'Coche', 'definition': 'Car'},
      {'term': 'Tiempo', 'definition': 'Time/Weather'},
    ];

    final frenchCards = [
      {'term': 'Bonjour', 'definition': 'Hello'},
      {'term': 'Merci', 'definition': 'Thank you'},
      {'term': 'S\'il vous plaît', 'definition': 'Please'},
      {'term': 'Au revoir', 'definition': 'Goodbye'},
      {'term': 'Eau', 'definition': 'Water'},
      {'term': 'Maison', 'definition': 'House'},
      {'term': 'Chien', 'definition': 'Dog'},
      {'term': 'Chat', 'definition': 'Cat'},
      {'term': 'Livre', 'definition': 'Book'},
      {'term': 'Table', 'definition': 'Table'},
      {'term': 'Chaise', 'definition': 'Chair'},
      {'term': 'Fenêtre', 'definition': 'Window'},
      {'term': 'Porte', 'definition': 'Door'},
      {'term': 'Voiture', 'definition': 'Car'},
      {'term': 'Temps', 'definition': 'Time/Weather'},
    ];

    final biologyCards = [
      {'term': 'Cell', 'definition': 'The basic unit of life'},
      {'term': 'DNA', 'definition': 'Deoxyribonucleic acid - genetic material'},
      {'term': 'Mitosis', 'definition': 'Cell division that produces identical diploid cells'},
      {'term': 'Meiosis', 'definition': 'Cell division that produces gametes'},
      {'term': 'Photosynthesis', 'definition': 'Process plants use to make food from sunlight'},
      {'term': 'Respiration', 'definition': 'Process of breaking down glucose for energy'},
      {'term': 'Enzyme', 'definition': 'Protein that catalyzes biochemical reactions'},
      {'term': 'Chromosome', 'definition': 'Structure containing DNA and proteins'},
      {'term': 'Gene', 'definition': 'Unit of heredity'},
      {'term': 'Protein', 'definition': 'Large molecule made of amino acids'},
      {'term': 'Amino Acid', 'definition': 'Building block of proteins'},
      {'term': 'Nucleus', 'definition': 'Control center of the cell'},
      {'term': 'Cytoplasm', 'definition': 'Jelly-like substance inside cells'},
      {'term': 'Membrane', 'definition': 'Barrier that controls what enters/exits cells'},
      {'term': 'ATP', 'definition': 'Adenosine triphosphate - cellular energy currency'},
    ];

    for (final cardData in spanishCards) {
      final flashcard = Flashcard(
        term: cardData['term']!,
        definition: cardData['definition']!,
        setId: spanishSetId,
      );
      await _dbHelper.insertFlashcard(flashcard);
    }

    for (final cardData in frenchCards) {
      final flashcard = Flashcard(
        term: cardData['term']!,
        definition: cardData['definition']!,
        setId: frenchSetId,
      );
      await _dbHelper.insertFlashcard(flashcard);
    }

    for (final cardData in biologyCards) {
      final flashcard = Flashcard(
        term: cardData['term']!,
        definition: cardData['definition']!,
        setId: biologySetId,
      );
      await _dbHelper.insertFlashcard(flashcard);
    }
  }
}