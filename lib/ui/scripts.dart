/// The letters that a language is written with: the font that has them, and how
/// much room they need.
///
/// Flutter reads every font that a text names as soon as it draws that text. So
/// only the one of the chosen language is named, or the start would wait for
/// all of them. Other letters, such as those of a note, are shown in the font
/// of the phone.
enum Script {
  // Many people who read English in India write their notes in Hindi.
  latin(['PoppinsDevanagari'], line: 0),
  devanagari(['PoppinsDevanagari'], line: 1.42),
  bengali(['AnekBangla'], line: 1.34),
  gurmukhi(['AnekGurmukhi'], line: 1.34),
  gujarati(['AnekGujarati'], line: 1.36),
  tamil(['AnekTamil'], line: 1.36),
  // Joined letters stand below each other, up to three of them.
  telugu(['AnekTelugu'], line: 1.48),
  kannada(['AnekKannada'], line: 1.38),
  malayalam(['AnekMalayalam'], line: 1.3);

  const Script(this.fonts, {required this.line});

  factory Script.of(String language) => switch (language) {
    'hi' || 'mr' => devanagari,
    'bn' => bengali,
    'pa' => gurmukhi,
    'gu' => gujarati,
    'ta' => tamil,
    'te' => telugu,
    'kn' => kannada,
    'ml' => malayalam,
    _ => latin,
  };

  /// For letters that the first font of the app does not have.
  final List<String> fonts;

  /// How high a line is at least, for each pixel of the size of its letters.
  /// Their marks stand above and below, so two lines would touch otherwise.
  final double line;
}
