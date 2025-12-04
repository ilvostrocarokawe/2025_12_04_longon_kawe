import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:reactive_forms/reactive_forms.dart";
import "package:talker_riverpod_logger/talker_riverpod_logger.dart";

void main() {
  runApp(
    ProviderScope(
      // a simple logger for riverpod states
      // you can ignore this if you don't want it
      observers: [
        TalkerRiverpodObserver(
          settings: const TalkerRiverpodLoggerSettings(
            printProviderDisposed: true,
          ),
        ),
      ],
      // a configuration that denies retries when a provider fails
      // you can ignore this if you don't want it
      retry: (retryCount, error) {
        return null;
      },
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color.fromARGB(255, 2, 63, 113),
        ),
      ),
      home: const ReviewListScreen(),
    );
  }
}

class Review {
  Review({
    required this.id,
    required this.title,
    required this.rating,
    this.comment,
  });
  final int id;
  final String title;
  final int rating;
  final String? comment;
}

class ReviewListScreen extends StatefulWidget {
  const ReviewListScreen({super.key});

  @override
  State<ReviewListScreen> createState() => _ReviewListScreenState();
}

class _ReviewListScreenState extends State<ReviewListScreen> {
  final List<Review> reviews = [];
  int nextId = 0;

  Future<void> _openForm({Review? editing}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReviewFormScreen(existingReview: editing),
      ),
    );

    if (result == null) return;

    setState(() {
      if (editing != null) {
        final index = reviews.indexWhere((r) => r.id == editing.id);
        if (index != -1) {
          reviews[index] = Review(
            id: editing.id,
            title: result["title"]! as String,
            comment: result["comment"] as String?,
            rating: result["rating"]! as int,
          );
        }
      } else {
        reviews.add(
          Review(
            id: nextId++,
            title: result["title"] as String,
            comment: result["comment"] as String?,
            rating: result["rating"] as int,
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("MyFork Reviews")),
      body: reviews.isEmpty
          ? const Center(child: Text("Reviews are yet to be added"))
          : ListView.builder(
              itemCount: reviews.length,
              itemBuilder: (context, index) {
                final r = reviews[index];

                return ListTile(
                  title: Text(r.title),
                  subtitle: Text(r.comment ?? "No comment"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text("⭐ ${r.rating}"),
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _openForm(editing: r),
                      ),
                    ],
                  ),
                );
              },
            ),

      floatingActionButton: FloatingActionButton(
        onPressed: _openForm,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class ReviewFormScreen extends StatefulWidget {
  const ReviewFormScreen({super.key, this.existingReview});
  final Review? existingReview;

  @override
  State<ReviewFormScreen> createState() => _ReviewFormScreenState();
}

class _ReviewFormScreenState extends State<ReviewFormScreen> {
  late FormGroup form;

  @override
  void initState() {
    super.initState();
    form = fb.group({
      "title": FormControl<String>(
        value: widget.existingReview?.title ?? "",
        validators: [Validators.required, Validators.minLength(3)],
      ),
      "comment": FormControl<String>(
        value: widget.existingReview?.comment ?? "",
      ),
      "rating": FormControl<int>(
        value: widget.existingReview?.rating ?? 1,
        validators: [Validators.required, Validators.min(1), Validators.max(5)],
      ),
    });
  }

  void _save() {
    if (form.valid) {
      Navigator.pop(context, form.value);
    } else {
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingReview == null ? "New Review" : "Edit Review"),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ReactiveForm(
          formGroup: form,
          child: Column(
            children: [
              ReactiveTextField(
                formControlName: "title",
                decoration: const InputDecoration(labelText: "Title"),
                maxLength: 50,
                validationMessages: {
                  ValidationMessage.required: (_) => "Title is required",
                  "minLength": (_) => "Title must be at least 3 characters",
                },
              ),
              const SizedBox(height: 16),
              ReactiveTextField(
                formControlName: "comment",
                decoration: const InputDecoration(labelText: "Comment (optional)"),
              ),
              const SizedBox(height: 16),
              ReactiveTextField(
                formControlName: "rating",
                decoration: const InputDecoration(labelText: "Rating (1-5)"),
                keyboardType: TextInputType.number,
                validationMessages: {
                  ValidationMessage.required: (_) => "Rating is required",
                  ValidationMessage.min: (_) => "Minimum 1",
                  ValidationMessage.max: (_) => "Maximum 5",
                },
              ),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  child: const Text("Save"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
