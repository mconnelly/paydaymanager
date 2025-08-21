import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DepletionWarning extends StatelessWidget {
  final DateTime depletionDate;

  const DepletionWarning({
    super.key,
    required this.depletionDate,
  });

  @override
  Widget build(BuildContext context) {
    final daysUntilDepletion = depletionDate.difference(DateTime.now()).inDays;
    final dateFormat = DateFormat('MMM dd, yyyy');
    
    return Card(
      color: Colors.orange.shade100,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              Icons.warning,
              color: Colors.orange.shade800,
              size: 32,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Balance Warning',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.orange.shade900,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    daysUntilDepletion <= 0
                        ? 'Your balance is negative!'
                        : 'Balance will go negative in $daysUntilDepletion days',
                    style: TextStyle(color: Colors.orange.shade800),
                  ),
                  Text(
                    'Date: ${dateFormat.format(depletionDate)}',
                    style: TextStyle(
                      color: Colors.orange.shade700,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}