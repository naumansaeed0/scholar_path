import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scholar_path/core/app_theme.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/core/validators.dart';
import 'package:scholar_path/flows/admin/widgets/empty_state_widget.dart';
import 'package:scholar_path/flows/student/widgets/loading_indicator.dart';
import 'package:scholar_path/models/class_model.dart';
import 'package:scholar_path/models/quiz_model.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/services/quiz_service.dart';
import 'package:scholar_path/widgets/common/custom_button.dart';
import 'package:scholar_path/widgets/common/custom_text_field.dart';
import 'package:uuid/uuid.dart';

@RoutePage()
class AddQuizScreen extends StatefulWidget {
  final String? quizId;
  final String? classId;

  const AddQuizScreen({
    super.key,
    this.quizId,
    this.classId,
  });

  @override
  State<AddQuizScreen> createState() => _AddQuizScreenState();
}

class _AddQuizScreenState extends State<AddQuizScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _timeLimitController = TextEditingController(text: '30');

  QuizModel? _editingQuiz;
  List<ClassModel> _teacherClasses = [];
  ClassModel? _selectedClass;
  List<QuizQuestion> _questions = [];
  bool _isSaving = false;
  bool _isLoadingData = true;
  int _timeLimitMinutes = 30;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  Future<void> _loadInitialData() async {
    if (!mounted) return;
    setState(() => _isLoadingData = true);

    try {
      final authService = context.read<AuthService>();
      final classService = context.read<ClassService>();
      final quizService = context.read<QuizService>();

      final user = authService.firebaseUser;
      if (user == null) throw Exception("Not authenticated");

      final results = await Future.wait([
        classService.getClassesByTeacher(user.uid),
        if (widget.quizId != null)
          quizService.getQuizByIdFuture(widget.quizId!)
        else
          Future.value(null),
      ]);

      final classes = results[0] as List<ClassModel>;
      final quiz = results[1] as QuizModel?;

      if (mounted) {
        setState(() {
          _teacherClasses = classes;

          // Safely find the class if classId passed
          if (widget.classId != null && classes.isNotEmpty) {
            try {
              _selectedClass = classes.firstWhere((c) => c.id == widget.classId);
            } catch (e) {
              _selectedClass = null;
            }
          } else if (classes.isNotEmpty) {
            // Default to first class if none selected
            _selectedClass = classes.first;
          }

          // Populate if editing
          if (quiz != null) {
            _editingQuiz = quiz;
            _titleController.text = quiz.title;
            _descriptionController.text = quiz.description;
            _questions = List.from(quiz.questions);
            _timeLimitMinutes = quiz.timeLimitMinutes;
            _timeLimitController.text = quiz.timeLimitMinutes.toString();

            // Select the class belonging to this quiz
            if (quiz.classId != null && classes.isNotEmpty) {
              try {
                _selectedClass = classes.firstWhere((c) => c.id == quiz.classId);
              } catch (e) {
                _selectedClass = null;
              }
            }
          }
          _isLoadingData = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingData = false;
          _error = "Error loading data: $e";
        });
      }
    }
  }

  void _addQuestion() {
    setState(() {
      _questions.add(const QuizQuestion(
        questionText: '',
        options: ['', '', '', ''],
        correctAnswerIndex: 0,
      ));
    });
  }

  void _removeQuestion(int index) {
    setState(() {
      _questions.removeAt(index);
    });
  }

  void _updateQuestion(int index, QuizQuestion question) {
    setState(() {
      _questions[index] = question;
    });
  }

  Future<void> _saveQuiz() async {
    if (!_formKey.currentState!.validate()) {
      _showFeedback("Please fix the errors in the form.", isError: true);
      return;
    }
    if (_questions.isEmpty) {
      _showFeedback("Please add at least one question.", isError: true);
      return;
    }
    if (_selectedClass == null && _teacherClasses.isNotEmpty) {
      _showFeedback("Please select a class.", isError: true);
      return;
    }

    setState(() => _isSaving = true);

    try {
      final quizService = context.read<QuizService>();
      final classService = context.read<ClassService>();
      final authService = context.read<AuthService>();
      final user = authService.firebaseUser;
      if (user == null) throw Exception("User not authenticated");

      if (widget.quizId == null) {
        // --- CREATE NEW QUIZ ---
        final newQuiz = QuizModel(
          id: const Uuid().v4(),
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          questions: _questions,
          timeLimitMinutes: _timeLimitMinutes,
          classId: _selectedClass?.id ?? '',
          createdByUserId: user.uid,
          createdAt: DateTime.now(),
        );

        await quizService.addQuiz(newQuiz);

        // --- LINK TO CLASS ---
        if (_selectedClass != null) {
          final currentClass = await classService.getClassByIdFuture(_selectedClass!.id);
          if (currentClass != null) {
            final updatedClass = currentClass.copyWith(
              quizIds: [...currentClass.quizIds, newQuiz.id],
            );
            await classService.updateClass(updatedClass);
          }
        }

        _showFeedback("Quiz created & linked successfully", isError: false);
      } else {
        // --- UPDATE EXISTING QUIZ ---
        final updatedQuiz = _editingQuiz!.copyWith(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          questions: _questions,
          timeLimitMinutes: _timeLimitMinutes,
          classId: _selectedClass?.id,
        );

        await quizService.updateQuiz(updatedQuiz);
        _showFeedback("Quiz updated successfully", isError: false);
      }

      if (mounted) context.router.pop();

    } catch (e) {
      _showFeedback("Error: ${e.toString()}", isError: true);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showFeedback(String message, {required bool isError}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _timeLimitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.quizId != null;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? "Edit Quiz" : "Create Quiz"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_task_outlined),
            onPressed: _addQuestion,
            tooltip: "Add Question",
          ),
        ],
      ),
      body: _isLoadingData
          ? const LoadingIndicator()
          : _error != null
          ? Center(child: Text(_error!))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.screenPadding / 2),
        child: Column(
          children: [
            // Info Card
            Card(
              elevation: theme.cardTheme.elevation,
              shape: theme.cardTheme.shape,
              margin: const EdgeInsets.symmetric(horizontal: AppConstants.screenPadding / 2),
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.mediumSpacing),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Class Selection
                      if (_teacherClasses.isNotEmpty) ...[
                        DropdownButtonFormField<ClassModel?>(
                          value: _selectedClass,
                          decoration: const InputDecoration(
                            labelText: "Assign to Class",
                            prefixIcon: Icon(Icons.class_outlined),
                          ),
                          items: _teacherClasses.map((classModel) {
                            return DropdownMenuItem(
                              value: classModel,
                              child: Text(classModel.name),
                            );
                          }).toList(),
                          onChanged: (ClassModel? value) {
                            setState(() {
                              _selectedClass = value;
                            });
                          },
                          validator: (value) => value == null ? "Please select a class" : null,
                        ),
                        const SizedBox(height: AppConstants.mediumSpacing),
                      ],
                      // Title
                      CustomTextField(
                        controller: _titleController,
                        label: "Quiz Title",
                        icon: Icons.title,
                        validator: Validators.validateName,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: AppConstants.itemSpacing),
                      // Description
                      CustomTextField(
                        controller: _descriptionController,
                        label: "Description",
                        icon: Icons.description_outlined,
                        maxLines: 3,
                        validator: (value) => Validators.validateField(value, fieldName: "Description"),
                        textInputAction: TextInputAction.newline,
                      ),
                      const SizedBox(height: AppConstants.itemSpacing),
                      // Time Limit
                      CustomTextField(
                        controller: _timeLimitController,
                        label: "Time Limit (min)",
                        icon: Icons.timer_outlined,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        onChanged: (value) {
                          _timeLimitMinutes = int.tryParse(value) ?? 30;
                        },
                        validator: (value) {
                          final minutes = int.tryParse(value ?? '');
                          if (minutes == null || minutes <= 0) return "Invalid time";
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppConstants.mediumSpacing),

            // Questions List
            if (_questions.isEmpty)
              const EmptyStateWidget(
                message: "No questions added yet.",
                icon: Icons.quiz_outlined,
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _questions.length,
                itemBuilder: (context, index) {
                  final question = _questions[index];
                  return _buildQuestionCard(index, question, theme);
                },
              ),

            const SizedBox(height: AppConstants.mediumSpacing),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppConstants.screenPadding / 2),
              child: CustomButton(
                text: isEditing ? "Update Quiz" : "Create & Publish Quiz",
                isLoading: _isSaving,
                onPressed: _saveQuiz,
                leadingIcon: isEditing ? Icons.save_outlined : Icons.cloud_upload,
              ),
            ),
            const SizedBox(height: AppConstants.mediumSpacing),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionCard(int index, QuizQuestion question, ThemeData theme) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: AppConstants.itemSpacing),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radius),
        side: BorderSide(color: theme.colorScheme.outline.withOpacity(0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.mediumSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text("Question ${index + 1}", style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                const Spacer(),
                IconButton(
                  icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
                  onPressed: () => _removeQuestion(index),
                  tooltip: "Remove",
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: AppConstants.itemSpacing),
            TextFormField(
              initialValue: question.questionText,
              decoration: const InputDecoration(labelText: "Question Text"),
              maxLines: 2,
              onChanged: (val) => _updateQuestion(index, question.copyWith(questionText: val)),
            ),
            const SizedBox(height: AppConstants.mediumSpacing),
            ...question.options.asMap().entries.map((entry) {
              final optIndex = entry.key;
              final optVal = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: TextFormField(
                  initialValue: optVal,
                  decoration: InputDecoration(
                    labelText: "Option ${String.fromCharCode(65 + optIndex)}",
                    suffixIcon: Radio<int>(
                      value: optIndex,
                      groupValue: question.correctAnswerIndex,
                      onChanged: (val) {
                        if (val != null) _updateQuestion(index, question.copyWith(correctAnswerIndex: val));
                      },
                    ),
                  ),
                  onChanged: (val) {
                    final newOpts = List<String>.from(question.options);
                    newOpts[optIndex] = val;
                    _updateQuestion(index, question.copyWith(options: newOpts));
                  },
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}