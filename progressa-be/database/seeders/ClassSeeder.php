<?php

namespace Database\Seeders;

use App\Models\SchoolClass;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class ClassSeeder extends Seeder
{
    public function run(): void
    {
        $academicYearId = DB::table('academic_years')->where('is_current', true)->value('id');

        $classes = [
            ['name' => '1ère Année 1', 'description' => 'Première année primaire'],
            ['name' => '2ème Année 1', 'description' => 'Deuxième année primaire'],
            ['name' => '3ème Année 1', 'description' => 'Troisième année primaire'],
            ['name' => '4ème Année 1', 'description' => 'Quatrième année primaire'],
            ['name' => '5ème Année 1', 'description' => 'Cinquième année primaire'],
            ['name' => '6ème Année 1', 'description' => 'Sixième année primaire'],
        ];

        foreach ($classes as $classData) {
            $slug = Str::slug($classData['name']);

            SchoolClass::updateOrCreate(
                ['slug' => $slug],
                [
                    'name' => $classData['name'],
                    'description' => $classData['description'],
                    'academic_year_id' => $academicYearId,
                ]
            );
        }
    }
}
