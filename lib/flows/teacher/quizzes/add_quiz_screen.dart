import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:scholar_path/core/app_colors.dart';
import 'package:scholar_path/core/app_constants.dart';
import 'package:scholar_path/core/app_fonts.dart';
import 'package:scholar_path/core/routes/app_router.dart';
import 'package:scholar_path/core/validators.dart';
import 'package:scholar_path/models/quiz_model.dart';
import 'package:scholar_path/models/class_model.dart';
import 'package:scholar_path/services/quiz_service.dart';
import 'package:scholar_path/services/class_service.dart';
import 'package:scholar_path/services/auth_service.dart';
import 'package:uuid/uuid.dart';

@RoutePage()
class AddQuizScreen extends StatefulWidget {
  final String? quizId;
  final String? classId; // Optional class association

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
  
  final QuizService _quizService = QuizService();
  final ClassService _classService = ClassService();
  final AuthService _authService = AuthService();
  
  QuizModel? _editingQuiz;
  List<ClassModel> _teacherClasses = [];
  ClassModel? _selectedClass;
  List<QuizQuestion> _questions = [];
  bool _isLoading = false;
  bool _loadingClasses = true;
  int _timeLimitMinutes = 30;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      // Load teacher's classes
      final user = _authService.currentUser;
      if (user != null) {
        final classes = await _classService.getClassesByTeacher(user.uid);
        setState(() {
          _teacherClasses = classes;
          _loadingClasses = false;
        });
        
        // If classId is provided, select that class
        if (widget.classId != null) {
          _selectedClass = classes.firstWhere(
            (c) => c.id == widget.classId,
            orElse: () => classes.isNotEmpty ? classes.first : ClassModel(
              id: '',
              name: 'No Class',
              semesterId: '',
              teacherId: '',
              studentIds: [],
              quizIds: [],
              materialIds: [],
              createdAt: DateTime.now(),
              archived: false,
            ),
          );
        }
      }
      
      // Load quiz data if editing
    if (widget.quizId != null) {
        await _loadQuizData();
      }
    } catch (e) {
      debugPrint("Error loading initial data: $e");
      setState(() => _loadingClasses = false);
    }
  }

  Future<void> _loadQuizData() async {
    final quiz = await _quizService.getQuiz(widget.quizId!);
    if (quiz != null) {
      _editingQuiz = quiz;
      _titleController.text = quiz.title;
      _descriptionController.text = quiz.description;
      _questions = List.from(quiz.questions);
      _timeLimitMinutes = quiz.timeLimitMinutes;
      setState(() {});
    }
  }

  void _addQuestion() {
    setState(() {
      _questions.add(QuizQuestion(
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
    if (!_formKey.currentState!.validate()) return;
    if (_questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please add at least one question"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (_selectedClass == null && _teacherClasses.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select a class"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = _authService.currentUser;
      if (user == null) {
        throw Exception("User not authenticated");
      }

      if (widget.quizId == null) {
        // Creating new quiz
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
        
        await _quizService.addQuiz(newQuiz);
        
        // Add quiz to selected class if class is selected
        if (_selectedClass != null) {
          final updatedClass = _selectedClass!.copyWith(
            quizIds: [..._selectedClass!.quizIds, newQuiz.id],
          );
          await _classService.updateClass(updatedClass);
        }
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Quiz created successfully"),
              backgroundColor: Colors.green,
            ),
          );
          context.router.pop();
          context.router.pop();
          context.router.push(const QuizListTeacherRoute());
        }
      } else {
        // Updating existing quiz
        final updatedQuiz = _editingQuiz!.copyWith(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          questions: _questions,
          timeLimitMinutes: _timeLimitMinutes,
        );
        
        await _quizService.updateQuiz(updatedQuiz);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Quiz updated successfully"),
              backgroundColor: Colors.green,
            ),
          );
          context.router.pop();
          context.router.pop();
          context.router.push(const QuizListTeacherRoute());
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error: ${e.toString()}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.quizId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? "Edit Quiz" : "Create Quiz"),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_task),
            onPressed: _addQuestion,
            tooltip: "Add Question",
          ),
        ],
      ),
      body: _loadingClasses
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppConstants.screenPadding),
              child: Column(
                children: [
                  // Quiz Info Card
                  Card(
                    elevation: AppConstants.cardElevation,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppConstants.screenPadding),
        child: Form(
          key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header
                            Center(
          child: Column(
            children: [
                                  Icon(
                                    isEditing ? Icons.edit : Icons.quiz,
                                    size: 60,
                                    color: AppColors.primary.withOpacity(0.8),
                                  ),
                                  const SizedBox(height: AppConstants.mediumSpacing),
                                  Text(
                                    isEditing ? "Edit Quiz" : "Create New Quiz",
                                    style: AppFonts.headlineMedium.copyWith(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: AppConstants.smallSpacing),
                                  Text(
                                    isEditing 
                                        ? "Update quiz information and questions"
                                        : "Create a quiz to test your students' knowledge",
                                    style: AppFonts.bodyMedium.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppConstants.screenPaddingLarge),

                            // Class Selection (only show if not editing and classes available)
                            if (!isEditing && _teacherClasses.isNotEmpty) ...[
                              Text(
                                "Assign to Class",
                                style: AppFonts.titleLarge.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: AppConstants.mediumSpacing),
                              DropdownButtonFormField<ClassModel>(
                                value: _selectedClass,
                                decoration: const InputDecoration(
                                  labelText: "Select Class",
                                  prefixIcon: Icon(Icons.class_, color: AppColors.primary),
                                  border: OutlineInputBorder(),
                                ),
                                items: _teacherClasses.map((classModel) {
                                  return DropdownMenuItem(
                                    value: classModel,
                                    child: Text(classModel.name),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  setState(() {
                                    _selectedClass = value;
                                  });
                                },
                                validator: (value) => value == null ? "Please select a class" : null,
                              ),
                              const SizedBox(height: AppConstants.screenPaddingLarge),
                            ],

                            // Quiz Title
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: "Quiz Title",
                                prefixIcon: Icon(Icons.title, color: AppColors.primary),
                  border: OutlineInputBorder(),
                                hintText: "Enter quiz title",
                              ),
                              validator: Validators.validateName,
                            ),
                            const SizedBox(height: AppConstants.itemSpacing),

                            // Description
                            TextFormField(
                              controller: _descriptionController,
                              maxLines: 3,
                              decoration: const InputDecoration(
                                labelText: "Description",
                                prefixIcon: Icon(Icons.description, color: AppColors.primary),
                                border: OutlineInputBorder(),
                                hintText: "Describe what this quiz covers",
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return "Description is required";
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: AppConstants.itemSpacing),

                            // Time Limit
                            TextFormField(
                              initialValue: _timeLimitMinutes.toString(),
                              decoration: const InputDecoration(
                                labelText: "Time Limit (minutes)",
                                prefixIcon: Icon(Icons.timer, color: AppColors.primary),
                                border: OutlineInputBorder(),
                                hintText: "30",
                              ),
                              keyboardType: TextInputType.number,
                              onChanged: (value) {
                                _timeLimitMinutes = int.tryParse(value) ?? 30;
                              },
                              validator: (value) {
                                final minutes = int.tryParse(value ?? '');
                                if (minutes == null || minutes <= 0) {
                                  return "Please enter a valid time limit";
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: AppConstants.mediumSpacing),

                  // Questions Section
                  Card(
                    elevation: AppConstants.cardElevation,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppConstants.screenPadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.quiz, color: AppColors.primary),
                              const SizedBox(width: AppConstants.smallSpacing),
                              Text(
                                "Questions (${_questions.length})",
                                style: AppFonts.titleLarge.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Spacer(),
                              ElevatedButton.icon(
                                onPressed: _addQuestion,
                                icon: const Icon(Icons.add),
                                label: const Text("Add Question"),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppConstants.mediumSpacing),
                          
                          if (_questions.isEmpty)
                            Center(
                              child: Column(
                                children: [
                                  Icon(Icons.quiz, size: 48, color: AppColors.textSecondary),
                                  const SizedBox(height: AppConstants.mediumSpacing),
                                  Text(
                                    "No questions added yet",
                                    style: AppFonts.titleMedium.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: AppConstants.smallSpacing),
                                  Text(
                                    "Add questions to make this quiz functional",
                                    style: AppFonts.bodyMedium.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            )
                          else
                            ..._questions.asMap().entries.map((entry) {
                              final index = entry.key;
                              final question = entry.value;
                              return _buildQuestionCard(index, question);
                            }).toList(),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: AppConstants.mediumSpacing),

                  // Save Button
              SizedBox(
                width: double.infinity,
                    child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                        ),
                      ),
                      icon: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Icon(
                              isEditing ? Icons.save : Icons.add,
                              color: Colors.white,
                            ),
                      label: Text(
                        _isLoading 
                            ? (isEditing ? "Updating..." : "Creating...")
                            : (isEditing ? "Update Quiz" : "Create Quiz"),
                        style: AppFonts.bodyLarge.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: _isLoading ? null : _saveQuiz,
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildQuestionCard(int index, QuizQuestion question) {
    return Card(
      elevation: AppConstants.cardElevation,
      margin: const EdgeInsets.only(bottom: AppConstants.itemSpacing),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.smallSpacing,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                  ),
                  child: Text(
                    "Q${index + 1}",
                    style: AppFonts.bodySmall.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _removeQuestion(index),
                  tooltip: "Remove Question",
              ),
            ],
          ),
            const SizedBox(height: AppConstants.mediumSpacing),
            
            // Question Text
            TextFormField(
              initialValue: question.questionText,
              decoration: const InputDecoration(
                labelText: "Question",
                border: OutlineInputBorder(),
                hintText: "Enter your question here",
              ),
              maxLines: 2,
              onChanged: (value) {
                _updateQuestion(index, question.copyWith(questionText: value));
              },
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Question is required";
                }
                return null;
              },
            ),
            const SizedBox(height: AppConstants.itemSpacing),
            
            // Options
            Text(
              "Options:",
              style: AppFonts.bodyMedium.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppConstants.smallSpacing),
            
            ...question.options.asMap().entries.map((optionEntry) {
              final optionIndex = optionEntry.key;
              final option = optionEntry.value;
              
              return Padding(
                padding: const EdgeInsets.only(bottom: AppConstants.smallSpacing),
                child: TextFormField(
                  initialValue: option,
                  decoration: InputDecoration(
                    labelText: "Option ${String.fromCharCode(65 + optionIndex)}",
                    border: const OutlineInputBorder(),
                    hintText: "Enter option ${String.fromCharCode(65 + optionIndex)}",
                    suffixIcon: Radio<int>(
                      value: optionIndex,
                      groupValue: question.correctAnswerIndex,
                      onChanged: (value) {
                        if (value != null) {
                          _updateQuestion(index, question.copyWith(correctAnswerIndex: value));
                        }
                      },
                    ),
                  ),
                  onChanged: (value) {
                    final newOptions = List<String>.from(question.options);
                    newOptions[optionIndex] = value;
                    _updateQuestion(index, question.copyWith(options: newOptions));
                  },
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Option ${String.fromCharCode(65 + optionIndex)} is required";
                    }
                    return null;
                  },
                ),
              );
            }),
            
            const SizedBox(height: AppConstants.smallSpacing),
            Text(
              "Correct Answer: Option ${String.fromCharCode(65 + question.correctAnswerIndex)}",
              style: AppFonts.bodySmall.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
