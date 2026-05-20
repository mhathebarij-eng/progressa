<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class TimetableSeeder extends Seeder
{
    public function run(): void
    {
        $classes = DB::table('school_classes')->get();
        $termId = DB::table('academic_terms')->where('is_current', true)->value('id');

        $teacherRoleId = DB::table('roles')->where('slug', 'teacher')->value('id');
        // We still fetch all teachers as a fallback or for object retrieval
        $allTeachers = DB::table('users')->where('role_id', $teacherRoleId)->get();

        if ($allTeachers->isEmpty() || $classes->isEmpty() || ! $termId) {
            return;
        }

        $subjects = DB::table('subjects')->get();
        $days = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday'];
        $busyTeachers = []; // Format: $busyTeachers[$day][$startTime][] = $teacherId

        foreach ($classes as $class) {
            foreach ($days as $day) {
                $sessionsCount = rand(3, 4);
                $startHour = 8;

                $usedSubjectIds = [];

                for ($i = 0; $i < $sessionsCount; $i++) {
                    $startTime = sprintf('%02d:00:00', $startHour);
                    
                    $availableSubjects = $subjects->reject(function ($subject) use ($usedSubjectIds) {
                        return in_array($subject->id, $usedSubjectIds);
                    });

                    if ($availableSubjects->isEmpty()) {
                        break;
                    }

                    // We need to find a subject for which an available teacher exists
                    $foundMatch = false;
                    
                    // Shuffle available subjects to maintain randomness
                    $shuffledSubjects = $availableSubjects->shuffle();

                    foreach ($shuffledSubjects as $subject) {
                        // Assign a teacher specifically assigned to this subject
                        $assignedTeacherIds = DB::table('subject_teacher')
                            ->where('subject_id', $subject->id)
                            ->pluck('teacher_id');

                        $candidates = $allTeachers->whereIn('id', $assignedTeacherIds);
                        
                        if ($candidates->isEmpty()) {
                            // Fallback to any teacher if none assigned to subject (to avoid deadlock in seeder)
                            $candidates = $allTeachers;
                        }

                        // Filter out teachers already busy at this time
                        $availableTeachers = $candidates->reject(function ($t) use ($busyTeachers, $day, $startTime) {
                            return isset($busyTeachers[$day][$startTime]) && in_array($t->id, $busyTeachers[$day][$startTime]);
                        });

                        if ($availableTeachers->isNotEmpty()) {
                            $teacher = $availableTeachers->random();
                            $usedSubjectIds[] = $subject->id;
                            $busyTeachers[$day][$startTime][] = $teacher->id;
                            
                            DB::table('timetables')->updateOrInsert(
                                [
                                    'academic_term_id' => $termId,
                                    'school_class_id' => $class->id,
                                    'day_of_week' => $day,
                                    'start_time' => $startTime,
                                ],
                                [
                                    'subject_id' => $subject->id,
                                    'user_id' => $teacher->id,
                                    'end_time' => sprintf('%02d:00:00', $startHour + 2),
                                    'room' => 'Salle '.rand(1, 15),
                                    'created_at' => now(),
                                    'updated_at' => now(),
                                ]
                            );
                            $foundMatch = true;
                            break;
                        }
                    }

                    if (!$foundMatch) {
                        // If no subject+teacher combo works for this slot, we might need to skip or relax constraint
                        // For a seeder, skipping this slot for this class is better than a collision
                    }

                    $startHour += 2;
                    if ($startHour == 12) {
                        $startHour = 14;
                    }
                }
            }
        }
    }
}
