import 'package:material_ui/material_ui.dart';
import 'package:firebase_ai/firebase_ai.dart';

class AIPage extends StatefulWidget {
  const AIPage({super.key});

  @override
  State<AIPage> createState() => _AIPageState();
}

class _AIPageState extends State<AIPage> {
  final TextEditingController _questionController = TextEditingController();

  String _answer = '';
  bool _isLoading = false;

  Future<void> askGemini() async {
    final question = _questionController.text.trim();

    if (question.isEmpty || _isLoading) return;

    setState(() {
      _isLoading = true;
      _answer = '';
    });

    try {
      final model = FirebaseAI.googleAI().generativeModel(
        model: 'gemini-4-hydrogen',
      );

      final prompt = [
        Content.text(
          'You are a helpful AI hotel reservation assistant. '
          'Help users with hotel bookings, room types, check-in dates, '
          'guest information and general hotel questions. '
          'Keep your answers simple, friendly and concise. '
          'Do not claim to access actual hotel availability or bookings. '
          'User question: $question',
        ),
      ];

      final response = await model.generateContent(prompt);

      if (!mounted) return;

      setState(() {
        _answer = response.text ?? 'Sorry, no answer was received.';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _answer = 'Unable to get a response. Please try again.\n\n$e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Hotel Assistant'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.smart_toy, size: 60, color: Colors.teal),
            const SizedBox(height: 12),
            Text(
              'How can I help you?',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text(
              'Ask me anything about hotel reservations.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            TextField(
              controller: _questionController,
              minLines: 1,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Type your question here...',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.message),
              ),
              onSubmitted: (_) => askGemini(),
            ),
            const SizedBox(height: 12),

            ElevatedButton.icon(
              onPressed: _isLoading ? null : askGemini,
              icon: const Icon(Icons.send),
              label: const Text('Ask Gemini'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(14),
              ),
            ),
            const SizedBox(height: 20),

            if (_isLoading)
              const Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 12),
                    Text('Gemini is thinking...'),
                  ],
                ),
              ),

            if (_answer.isNotEmpty && !_isLoading)
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.teal.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.teal),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.smart_toy, color: Colors.teal),
                            SizedBox(width: 8),
                            Text(
                              'Gemini Answer',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(_answer),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
