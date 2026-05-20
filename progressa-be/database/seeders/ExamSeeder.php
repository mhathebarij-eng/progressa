<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class ExamSeeder extends Seeder
{
    public function run(): void
    {
        $classId = DB::table('school_classes')->value('id');
        $termId = DB::table('academic_terms')->where('is_current', true)->value('id');

        if (! $classId || ! $termId) {
            return;
        }

        $subjects = DB::table('subjects')->get();

        $types = [
            'Écrit',
            'Oral',
            'Pratique',
            'Synthèse',
        ];

        foreach ($subjects as $index => $subject) {
            $subjectName = $subject->name;

            // Assign type based on subject nature
            $type = $types[0]; // Default to Écrit

            if (Str::contains($subjectName, ['Artistique', 'Musicale', 'Physique', 'Technologique'])) {
                $type = $types[2]; // Pratique
            } elseif (Str::contains($subjectName, ['Arabe', 'Français', 'Anglais'])) {
                // Languages often have Oral as well as Written/Synthèse
                $type = ($index % 2 == 0) ? $types[1] : $types[3]; // Alternating between Oral and Synthèse for variety
            } else {
                $type = ($index % 2 == 0) ? $types[0] : $types[3]; // Alternating between Écrit and Synthèse
            }

            DB::table('exams')->updateOrInsert(
                [
                    'academic_term_id' => $termId,
                    'school_class_id' => $classId,
                    'subject_id' => $subject->id,
                ],
                [
                    'title' => $type.' - '.$subjectName,
                    'type' => $type,
                    'date' => now()->addDays(15 + $index)->format('Y-m-d'),
                    'start_time' => '08:30:00',
                    'end_time' => '10:30:00',
                    'room' => 'Salle '.($index + 1),
                    'created_at' => now(),
                    'updated_at' => now(),
                ]
            );
        }
    }
}
