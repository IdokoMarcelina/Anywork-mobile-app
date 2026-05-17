import 'package:anywork_frontend/pages/task_details.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class TaskCard extends StatelessWidget {
  final double width;
  final Map<String, dynamic> task;

  const TaskCard({super.key, required this.width, required this.task});

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat("#,##0", "en_US");

    final String work = task['category'] ?? 'Task';
    final String location = task['location'] ?? 'N/A';
    final String status = task['status'] ?? 'available';

    final budget = task['budget'] as Map<String, dynamic>?;
    final double amount = (budget?['amount'] as num?)?.toDouble() ?? 0;

    final bool isAssigned = status == 'assigned' || status == 'ongoing';
    final poster = task['poster'];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                (status == 'open' || status == 'available') ? "Open" : "Closed",
                style: TextStyle(
                  color: (status == 'open' || status == 'available') ? Colors.green : Colors.red,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                "₦${formatter.format(amount.toInt())}",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Text(
            work,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),

          const SizedBox(height: 6),

          Row(
            children: [
              const Icon(Icons.location_on, size: 16),
              const SizedBox(width: 5),
              Expanded(child: Text(location)),
            ],
          ),

          const SizedBox(height: 15),

          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => TaskDetails(task: task)),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text("Details", style: TextStyle(color: Colors.white)),
                ),
              ),
              if (isAssigned && poster != null) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      final Map<String, dynamic> recipient;
                      if (poster is Map) {
                        recipient = Map<String, dynamic>.from(poster);
                      } else {
                        recipient = <String, dynamic>{'_id': poster.toString(), 'name': 'Employer'};
                      }
                      context.push('/chat-room', extra: <String, dynamic>{
                        'recipient': recipient,
                      });
                    },
                    icon: const Icon(Icons.message_outlined, size: 16),
                    label: const Text("Message Employer", style: TextStyle(fontSize: 10)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.black),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
