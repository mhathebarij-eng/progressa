<?php

namespace Database\Seeders;

use App\Models\Attendance;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class AttendanceSeeder extends Seeder
{
    public function run(): void
    {
        $termId = DB::table('academic_terms')->where('is_current', true)->value('id');

        $studentRoleId = DB::table('roles')->where('slug', 'student')->value('id');

        // Get all students
        $studentIds = DB::table('users')
            ->where('users.role_id', $studentRoleId)
            ->pluck('users.id');

        $reasons = [
            'Maladie',
            'Raison familiale',
            'Retard',
            'Rendez-vous médical',
        ];

        $sessions = [
            'Matin',
            'Après-midi',
        ];

        $statuses = ['present', 'absent', 'late', 'excused'];

        foreach ($studentIds as $studentId) {
            // Get student's current class
            $classId = DB::table('enrollments')
                ->where('student_id', $studentId)
                ->where('academic_year_id', DB::table('academic_years')->where('is_current', true)->value('id'))
                ->value('school_class_id');

            // Create 2-4 attendances per student
            $attendanceCount = rand(2, 4);

            for ($i = 0; $i < $attendanceCount; $i++) {
                $reason = $reasons[array_rand($reasons)];
                $session = $sessions[array_rand($sessions)];
                $status = $statuses[array_rand($statuses)];

                Attendance::create([
                    'academic_term_id' => $termId,
                    'student_id' => $studentId,
                    'school_class_id' => $classId, // Assign class ID
                    'date' => now()->subDays(rand(1, 30))->format('Y-m-d'),
                    'status' => $status,
                    'session' => $session,
                    'reason' => $reason,
                    'is_justified' => ($status === 'excused'),
                ]);
            }
        }
    }
}
