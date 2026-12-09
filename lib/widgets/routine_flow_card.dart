import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/habit.dart';
import '../screens/routine_flow_screen.dart';

class RoutineFlowCard extends StatelessWidget {
  final List<Habit> habits;
  final Function(Habit) onHabitCompleted;
  final VoidCallback onStateChanged;

  const RoutineFlowCard({
    super.key,
    required this.habits,
    required this.onHabitCompleted,
    required this.onStateChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Filter incomplete habits for the active routine queue
    final incompleteHabits = habits.where((h) => !h.isCompleted).toList();
    if (incompleteHabits.isEmpty) {
      return const SizedBox.shrink(); // Hide if all done for today
    }

    // Estimate total time based on remaining habits
    int estimatedMinutes = 0;
    for (var h in incompleteHabits) {
      if (h.type == HabitType.timer) {
        estimatedMinutes += (h.target - h.currentProgress).clamp(1, 120).toInt();
      } else {
        estimatedMinutes += 3; // ~3 mins average for check-off / counters
      }
    }

    final hour = DateTime.now().hour;
    String routineTitle;
    IconData routineIcon;
    LinearGradient cardGradient;

    if (hour < 12) {
      routineTitle = 'Morning Ritual Flow';
      routineIcon = Icons.wb_sunny_rounded;
      cardGradient = const LinearGradient(
        colors: [Color(0xFFEA580C), Color(0xFFF59E0B), Color(0xFFFBBF24)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    } else if (hour < 18) {
      routineTitle = 'Afternoon Focus Flow';
      routineIcon = Icons.bolt_rounded;
      cardGradient = const LinearGradient(
        colors: [Color(0xFF4F46E5), Color(0xFF7C3AED), Color(0xFFA855F7)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    } else {
      routineTitle = 'Evening Wind-Down Flow';
      routineIcon = Icons.nightlight_round;
      cardGradient = const LinearGradient(
        colors: [Color(0xFF312E81), Color(0xFF4338CA), Color(0xFF6366F1)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 22),
      decoration: BoxDecoration(
        gradient: cardGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: (cardGradient.colors.first).withOpacity(isDark ? 0.35 : 0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (ctx) => RoutineFlowScreen(
                  routineName: routineTitle,
                  habits: incompleteHabits,
                  onHabitCompleted: onHabitCompleted,
                  onStateChanged: onStateChanged,
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(18.0),
            child: Row(
              children: [
                // Glowing Pulse Icon Container
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.22),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withOpacity(0.35), width: 1.5),
                  ),
                  child: Icon(routineIcon, color: Colors.white, size: 26),
                ),
                const SizedBox(width: 14),

                // Routine details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              routineTitle,
                              style: GoogleFonts.plusJakartaSans(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'GUIDED',
                              style: GoogleFonts.plusJakartaSans(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${incompleteHabits.length} habits queued • ~$estimatedMinutes mins total',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white.withOpacity(0.88),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),

                // Play Button
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.12),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.play_arrow_rounded, color: Color(0xFF0F172A), size: 18),
                      const SizedBox(width: 4),
                      Text(
                        'Start Flow',
                        style: GoogleFonts.plusJakartaSans(
                          color: const Color(0xFF0F172A),
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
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
