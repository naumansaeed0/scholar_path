import 'package:flutter/material.dart';
import 'package:auto_route/auto_route.dart';
import 'package:scholar_path/models/quiz_model.dart';
import 'package:scholar_path/core/routes/app_router.dart';

@RoutePage()
class QuizResultScreen extends StatefulWidget {
  final int score;
  final int total;
  final Quiz quiz;

  const QuizResultScreen({
    super.key,
    required this.score,
    required this.total,
    required this.quiz,
  });

  @override
  State<QuizResultScreen> createState() => _QuizResultScreenState();
}

class _QuizResultScreenState extends State<QuizResultScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );

    final double scorePercentage = widget.score / widget.total;
    _animation = Tween<double>(begin: 0.0, end: scorePercentage).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final double scorePercentage = widget.score / widget.total;
    final percentage = (scorePercentage * 100).toStringAsFixed(0);

    String message;
    Color scoreColor;
    IconData feedbackIcon;

    if (scorePercentage >= 0.8) {
      message = "Excellent! 🎉 Keep up the great work.";
      scoreColor = Colors.green;
      feedbackIcon = Icons.star_rounded;
    } else if (scorePercentage >= 0.5) {
      message = "Good effort 👍 Review weak spots and try again.";
      scoreColor = Colors.orange;
      feedbackIcon = Icons.thumb_up_rounded;
    } else {
      message = "Don't worry! 💡 Revise the material and retry.";
      scoreColor = Colors.red;
      feedbackIcon = Icons.lightbulb_outline_rounded;
    }

    return WillPopScope(
      onWillPop: () async => false, // disable back button
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false, // remove back button
          title: const Text(
            'Quiz Result',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Your Score',
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                // Circular score indicator
                SizedBox(
                  height: 200,
                  width: 200,
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            height: 200,
                            width: 200,
                            child: CircularProgressIndicator(
                              value: _animation.value,
                              strokeWidth: 12,
                              backgroundColor: scoreColor.withOpacity(0.2),
                              valueColor:
                              AlwaysStoppedAnimation<Color>(scoreColor),
                            ),
                          ),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '$percentage%',
                                style:
                                theme.textTheme.displayMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: scoreColor,
                                ),
                              ),
                              Text('${widget.score} / ${widget.total}',
                                  style: theme.textTheme.headlineSmall),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 32),

                Column(
                  children: [
                    Icon(feedbackIcon, size: 40, color: scoreColor),
                    const SizedBox(height: 8),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: scoreColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),

                // Retry Quiz button
                OutlinedButton.icon(
                  onPressed: () {
                    context.router.replace(
                      QuizQuestionRoute(quiz: widget.quiz),
                    );
                  },
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Retry Quiz'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30.0)),
                    side: BorderSide(color: theme.primaryColor, width: 2),
                    textStyle: const TextStyle(fontSize: 16),
                  ),
                ),

                const SizedBox(height: 16),

                // Back to Quiz List button
                OutlinedButton.icon(
                  onPressed: () {
                    context.pop();
                  },
                  icon: const Icon(Icons.list_rounded),
                  label: const Text('Back to Quiz List'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30.0)),
                    side: BorderSide(color: theme.primaryColor, width: 2),
                    textStyle: const TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
