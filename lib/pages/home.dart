import 'package:anywork_frontend/core/providers/auth_provider.dart';
import 'package:anywork_frontend/core/providers/task_provider.dart';
import 'package:anywork_frontend/pages/task_card.dart';
import 'package:anywork_frontend/utilities/colors.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      context.read<TaskProvider>().fetchTasks();
    });
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    final taskProvider = context.watch<TaskProvider>();
    final auth = context.watch<AuthProvider>();

    final tasks = taskProvider.tasks;
    final isLoading = taskProvider.isLoading;
    final userName = auth.name;
    final avatarUrl = auth.avatar;

    return Scaffold(
      backgroundColor: AppColors.background,

      body: SafeArea(
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      /// HEADER
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 40,
                                backgroundColor: Colors.grey[200],
                                backgroundImage: avatarUrl != null
                                    ? NetworkImage(avatarUrl)
                                    : null,
                                child: avatarUrl == null
                                    ? Text(
                                        userName.isNotEmpty ? userName[0].toUpperCase() : "?",
                                        style: const TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black54,
                                        ),
                                      )
                                    : null,
                              ),
                              const SizedBox(width: 20),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Hello, $userName!",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                    ),
                                  ),
                                  const Text(
                                    "Ready to earn today?",
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const Icon(Icons.notification_add, size: 30),
                        ],
                      ),

                      SizedBox(height: width * 0.05),

                      /// HERO SECTION
                      Stack(
                        clipBehavior: Clip.hardEdge,
                        children: [
                          Container(
                            height: width * 0.65,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),

                          Positioned(
                            right: width * 0.08,
                            top: width * 0.30,
                            child: Container(
                              width: width * 0.47,
                              height: width * 0.47,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withOpacity(0.07),
                              ),
                            ),
                          ),

                          Positioned(
                            right: width * 0.03,
                            top: width * 0.3,
                            child: Icon(
                              Icons.payments_outlined,
                              size: width * 0.2,
                              color: Colors.white.withOpacity(0.25),
                            ),
                          ),

                          Positioned(
                            left: 0,
                            top: 0,
                            bottom: 0,
                            right: width * 0.35,
                            child: Padding(
                              padding: const EdgeInsets.all(28),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text(
                                    "Earn Quick Cash Today",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    "Find high-paying tasks near you.",
                                    style: TextStyle(color: Colors.white70),
                                  ),
                                  const SizedBox(height: 20),
                                  ElevatedButton(
                                    onPressed: () {},
                                    child: const Text("Browse Tasks"),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: height * 0.02),

                      /// TASK LIST
                      tasks.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.all(20),
                              child: Text("No tasks found"),
                            )
                          : Column(
                              children: tasks.map((task) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: TaskCard(width: width, task: task),
                                );
                              }).toList(),
                            ),
                    ],
                  ),
                ),
              ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/post-task'),
        backgroundColor: AppColors.accent,
        child: const Icon(Icons.add),
      ),
    );
  }
}
