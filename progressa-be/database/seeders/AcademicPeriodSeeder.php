<?php

namespace Database\Seeders;

use App\Models\AcademicTerm;
use App\Models\AcademicYear;
use Illuminate\Database\Seeder;

class AcademicPeriodSeeder extends Seeder
{
    public function run(): void
    {
        $year = AcademicYear::updateOrCreate(
            ['year' => '2025-2026'],
            [
                'start_date' => '2025-09-15',
                'end_date' => '2026-06-30',
                'is_current' => true,
            ]
        );

        $terms = [
            ['name' => 'Premier Trimestre', 'start_date' => '2025-09-15', 'end_date' => '2025-12-20'],
            ['name' => 'Deuxième Trimestre', 'start_date' => '2026-01-02', 'end_date' => '2026-03-15'],
            ['name' => 'Troisième Trimestre', 'start_date' => '2026-04-01', 'end_date' => '2026-06-30'],
        ];

        foreach ($terms as $index => $termData) {
            AcademicTerm::updateOrCreate(
                ['academic_year_id' => $year->id, 'start_date' => $termData['start_date']],
                [
                    'name' => $termData['name'],
                    'end_date' => $termData['end_date'],
                    'is_current' => ($index === 1), // Let's say we are in 2nd term now
                ]
            );
        }
    }
}
