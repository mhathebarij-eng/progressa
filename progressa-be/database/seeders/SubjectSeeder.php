<?php

namespace Database\Seeders;

use App\Models\Subject;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class SubjectSeeder extends Seeder
{
    public function run(): void
    {

        $subjects = [
            // Domain: Langue Arabe
            ['name' => 'Arabe', 'code' => 'AR'],

            // Domain: Sciences et Technologie
            ['name' => 'Mathématiques', 'code' => 'MATH'],
            ['name' => 'Eveil Scientifique', 'code' => 'EVEIL'],
            ['name' => 'Education Technologique', 'code' => 'TECH'],

            // Domain: Social & Artistique
            ['name' => 'Education Islamique', 'code' => 'ISL'],
            ['name' => 'Histoire', 'code' => 'HIST'],
            ['name' => 'Géographie', 'code' => 'GEO'],
            ['name' => 'Education Civique', 'code' => 'CIV'],
            ['name' => 'Education Plastique', 'code' => 'ART'],
            ['name' => 'Education Musicale', 'code' => 'MUS'],
            ['name' => 'Education Physique', 'code' => 'EPS'],

            // Domain: Langues Étrangères
            ['name' => 'Français', 'code' => 'FR'],
            ['name' => 'Anglais', 'code' => 'ENG'],
        ];

        foreach ($subjects as $subjectData) {
            $slug = Str::slug($subjectData['name'].'-primary');

            Subject::updateOrCreate(
                ['slug' => $slug],
                [
                    'name' => $subjectData['name'],
                    'code' => $subjectData['code'],
                ]
            );
        }
    }
}
