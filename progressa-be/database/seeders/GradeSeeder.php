<?php

namespace Database\Seeders;

use App\Models\Grade;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class GradeSeeder extends Seeder
{
    public function run(): void
    {
        Grade::truncate(); // Using Eloquent truncate
        $classes = DB::table('school_classes')->get();
        $termId = DB::table('academic_terms')->where('is_current', true)->value('id');

        $teacherRoleId = DB::table('roles')->where('slug', 'teacher')->value('id');
        $teacherId = DB::table('users')->where('role_id', $teacherRoleId)->value('id');

        $studentRoleId = DB::table('roles')->where('slug', 'student')->value('id');
        $studentIds = DB::table('users')->where('role_id', $studentRoleId)->pluck('id');

        $subjectIds = DB::table('subjects')->pluck('id');

        if ($classes->isEmpty() || $studentIds->isEmpty() || $subjectIds->isEmpty()) {
            return;
        }

        $types = ['Écrit', 'Oral', 'Pratique', 'Synthèse'];

        $comments = ['Bon travail', 'Excellent', 'Peut mieux faire', 'Très bien'];

        foreach ($classes as $class) {
            // Get students enrolled in this class
            $enrolledStudentIds = DB::table('enrollments')
                ->where('school_class_id', $class->id)
                ->pluck('student_id');

            foreach ($enrolledStudentIds as $studentId) {
                // To avoid overloading with 1000s of grades, let's only do some subjects per student
                foreach ($subjectIds as $subjectId) {
                    if (rand(0, 10) > 6) { // 40% chance per subject-student
                        // Find an exam for this subject and class to link to
                        $examId = DB::table('exams')
                            ->where('subject_id', $subjectId)
                            ->where('school_class_id', $class->id)
                            ->value('id');

                        for ($j = 0; $j < 1; $j++) { // 1 grade per hit
                            $type = $types[array_rand($types)];

                            Grade::updateOrCreate(
                                [
                                    'academic_term_id' => $termId,
                                    'student_id' => $studentId,
                                    'subject_id' => $subjectId,
                                    'school_class_id' => $class->id,
                                    'exam_id' => $examId,
                                    'description' => $type,
                                ],
                                [
                                    'teacher_id' => $teacherId,
                                    'score' => rand(10, 19) + (rand(0, 75) / 100),
                                    'comments' => $comments[array_rand($comments)],
                                ]
                            );
                        }
                    }
                }
            }
        }
    }
}
