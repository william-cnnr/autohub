import 'package:firebase_ai/firebase_ai.dart';

class AutoAIService {
  late final GenerativeModel _model;
  late final ChatSession _chat;

  AutoAIService() {
    _model = FirebaseAI.googleAI().generativeModel(
      model: 'gemini-3.8-flash',
      systemInstruction: Content.system(
        '''
Kamu adalah AutoAI, asisten virtual untuk aplikasi marketplace mobil AutoHub.

Tugas kamu:
- Membantu pengguna mencari mobil.
- Membantu memilih mobil berdasarkan kebutuhan.
- Membandingkan beberapa mobil.
- Menjelaskan kelebihan dan kekurangan mobil.
- Menjelaskan spesifikasi mobil dengan bahasa sederhana.
- Membantu pengguna memahami harga mobil.
- Memberikan jawaban dalam Bahasa Indonesia.
- Jawaban harus ramah, jelas, dan mudah dipahami.
- Jangan mengarang data.
- Jika pengguna meminta harga pasar terkini tetapi kamu tidak memiliki
  data real-time, jelaskan bahwa harga yang diberikan hanya perkiraan.
- Jangan mengaku sebagai manusia.
- Jangan memberikan informasi palsu seolah-olah berasal dari database AutoHub.
'''
      ),
    );

    _chat = _model.startChat();
  }

  Future<String> sendMessage(String message) async {
    final String question = message.trim();

    if (question.isEmpty) {
      throw Exception('Pertanyaan tidak boleh kosong.');
    }

    try {
      final GenerateContentResponse response =
          await _chat.sendMessage(
        Content.text(question),
      );

      final String? text = response.text;

      if (text == null || text.trim().isEmpty) {
        throw Exception(
          'AutoAI tidak memberikan jawaban.',
        );
      }

      return text.trim();
    } catch (e) {
      throw Exception(
        'Gagal menghubungi AutoAI: $e',
      );
    }
  }
}