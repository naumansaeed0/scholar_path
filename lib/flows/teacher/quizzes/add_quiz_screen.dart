import 'package:auto_route/auto_route.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';

@RoutePage()
class AddQuizScreen extends StatefulWidget {
  final String? quizId;

  const AddQuizScreen({super.key, this.quizId});

  @override
  State<AddQuizScreen> createState() => _AddQuizScreenState();
}

class _AddQuizScreenState extends State<AddQuizScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  List<Map<String, dynamic>> _questions = [];
  bool _isLoading = false;
  bool _allowStudents = false;

  @override
  void initState() {
    super.initState();
    if (widget.quizId != null) {
      _loadQuizData();
    }
  }

  Future<void> _loadQuizData() async {
    final doc = await FirebaseFirestore.instance
        .collection('quizzes')
        .doc(widget.quizId)
        .get();

    final data = doc.data();
    if (data != null) {
      _titleController.text = data['title'] ?? '';
      _questions = List<Map<String, dynamic>>.from(data['questions'] ?? []);
      _allowStudents = data['allowStudents'] ?? false;
      setState(() {});
    }
  }

  void _addQuestion() {
    setState(() {
      _questions.add({
        'question': '',
        'options': ['', '', '', ''],
        'answerIndex': 0,
      });
    });
  }

  Future<void> _saveQuiz() async {
    if (!_formKey.currentState!.validate()) return;
    if (_questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Add at least one question")),
      );
      return;
    }

    setState(() => _isLoading = true);

    final quizData = {
      'title': _titleController.text.trim(),
      'questions': _questions,
      'allowStudents': _allowStudents,
      'createdAt': FieldValue.serverTimestamp(),
    };

    try {
      if (widget.quizId == null) {
        await FirebaseFirestore.instance.collection('quizzes').add(quizData);
      } else {
        await FirebaseFirestore.instance
            .collection('quizzes')
            .doc(widget.quizId)
            .update(quizData);
      }
      if (mounted) context.router.pop();
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.quizId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? "Edit Quiz" : "Add Quiz"),
        backgroundColor: AppColors.primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_task),
            onPressed: _addQuestion,
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: "Quiz Title",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                v == null || v.isEmpty ? "Title is required" : null,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: _questions.length,
                  itemBuilder: (context, index) {
                    final question = _questions[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            TextFormField(
                              initialValue: question['question'],
                              decoration: const InputDecoration(
                                labelText: "Question",
                                border: OutlineInputBorder(),
                              ),
                              onChanged: (v) =>
                              _questions[index]['question'] = v,
                            ),
                            const SizedBox(height: 8),
                            ...List.generate(4, (i) {
                              return Padding(
                                padding:
                                const EdgeInsets.symmetric(vertical: 4),
                                child: TextFormField(
                                  initialValue: question['options'][i],
                                  decoration: InputDecoration(
                                    labelText: "Option ${i + 1}",
                                    border: const OutlineInputBorder(),
                                  ),
                                  onChanged: (v) =>
                                  _questions[index]['options'][i] = v,
                                ),
                              );
                            }),
                            DropdownButton<int>(
                              value: question['answerIndex'],
                              items: List.generate(
                                4,
                                    (i) => DropdownMenuItem(
                                  value: i,
                                  child: Text("Correct Answer: Option ${i + 1}"),
                                ),
                              ),
                              onChanged: (v) {
                                setState(() {
                                  _questions[index]['answerIndex'] = v ?? 0;
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              SwitchListTile(
                value: _allowStudents,
                onChanged: (val) {
                  setState(() {
                    _allowStudents = val;
                  });
                },
                title: const Text("Allow students to take this quiz"),
                activeColor: AppColors.primary,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveQuiz,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                    isEditing ? "Update Quiz" : "Add Quiz",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
