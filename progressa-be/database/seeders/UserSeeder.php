<?php

namespace Database\Seeders;

use App\Models\Enrollment;
use App\Models\ParentProfile;
use App\Models\StudentProfile;
use App\Models\TeacherProfile;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;

class UserSeeder extends Seeder
{
    public function run(): void
    {
        $adminRole = DB::table('roles')->where('slug', 'admin')->first();
        $teacherRole = DB::table('roles')->where('slug', 'teacher')->first();
        $studentRole = DB::table('roles')->where('slug', 'student')->first();
        $parentRole = DB::table('roles')->where('slug', 'parent')->first();

        $academicYearId = DB::table('academic_years')->where('year', '2025-2026')->value('id');
        $classes = DB::table('school_classes')->get();
        $subjects = DB::table('subjects')->get();

        if (!$studentRole || !$parentRole || $classes->isEmpty()) {
            return;
        }

        // 1. Admin
        $admin = User::updateOrCreate(
            ['email' => 'admin@gmail.com'],
            [
                'first_name' => 'Anis',
                'last_name' => 'Belhadj',
                'password' => Hash::make('password123'),
                'phone' => '+21698765432',
                'gender' => 'male',
                'status' => 'active',
                'role_id' => $adminRole->id,
            ]
        );

        // 2. Teachers (Assigning to Subjects)
        $teacherNames = [
            'Mehdi Ben Romdhane',
            'Sami Touati',
            'Laila Ben Ali',
            'Yassine Ayari',
            'Fatma Jlassi',
            'Mounir Gharbi',
            'Sonia Mansour',
            'Ali Trabelsi',
            'Rim Amari',
            'Khaled Ben Amor',
            'Houda Zribi',
            'Faten Sellami',
            'Nouri Gammoudi',
            'Saloua Rekik',
            'Walid Jouini',
            'Amira Kallel',
            'Zied Chaabouni',
            'Ines Haddad',
            'Moncef Berrached',
            'Néjoua Dridi',
        ];

        // Create teachers first
        $teacherIds = [];
        foreach ($teacherNames as $index => $name) {
            $email = 'teacher' . ($index + 1) . '@gmail.com';
            $names = explode(' ', $name);
            $teacher = User::updateOrCreate(
                ['email' => $email],
                [
                    'first_name' => $names[0],
                    'last_name' => $names[1] ?? '',
                    'password' => Hash::make('password123'),
                    'phone' => '+216' . rand(20000000, 59999999),
                    'gender' => ($index % 2 == 0) ? 'male' : 'female',
                    'status' => 'active',
                    'role_id' => $teacherRole->id,
                ]
            );
            $teacherIds[] = $teacher->id;

            TeacherProfile::updateOrCreate(['user_id' => $teacher->id]);
        }

        // Assign Teachers to Subjects (2 teachers per subject, round-robin pool)
        $teacherPointer = 0;
        foreach ($subjects as $subject) {
            // Assign 2 distinct teachers to this subject
            for ($i = 0; $i < 2; $i++) {
                $teacherId = $teacherIds[$teacherPointer % count($teacherIds)];
                DB::table('subject_teacher')->updateOrInsert([
                    'teacher_id' => $teacherId,
                    'subject_id' => $subject->id,
                ]);
                $teacherPointer++;
            }
        }

        // 3. Parents with 2-3 children
        $parentNames = [
            'Mohamed Mansour',
            'Sami Trabelsi',
            'Ali Ben Amor',
            'Fethi Jlassi',
            'Habib Gharbi',
            'Hamadi Amari',
            'Mongi Belhadj',
            'Ridha Zribi',
            'Taher Kallel',
            'Abdelkader Berrached',
            'Lazhar Dridi',
            'Bechir Jouini',
            'Mustapha Rekik',
            'Kamel Chaabouni',
            'Lamine Haddad',
        ];

        $parentIds = [];
        foreach ($parentNames as $index => $pData) {
            $email = 'parent' . ($index + 1) . '@gmail.com';
            $names = explode(' ', $pData);

            $parent = User::updateOrCreate(
                ['email' => $email],
                [
                    'first_name' => $names[0],
                    'last_name' => $names[1] ?? '',
                    'password' => Hash::make('password123'),
                    'phone' => '+216' . rand(20000000, 59999999),
                    'gender' => 'male',
                    'status' => 'active',
                    'role_id' => $parentRole->id,
                ]
            );
            $parentIds[] = $parent->id;

            ParentProfile::updateOrCreate(
                ['user_id' => $parent->id],
                [
                    'father_name' => $names[0] . ' ' . $names[1],
                    'mother_name' => 'Leila ' . $names[1],
                    'father_cin' => str_pad($index + 10000000, 8, '0', STR_PAD_LEFT),
                    'mother_cin' => str_pad($index + 20000000, 8, '0', STR_PAD_LEFT),
                ]
            );
        }

        // 4. Students (distributed among parents)
        $studentFirstNames = [
            'Adam',
            'Youssef',
            'Ahmed',
            'Emna',
            'Sarra',
            'Eya',
            'Malek',
            'Ghaith',
            'Melek',
            'Ranim',
            'Omar',
            'Kenan',
            'Lyna',
            'Mariem',
            'Selim',
            'Hédi',
            'Zineb',
            'Firas',
            'May',
            'Hamza',
            'Ines',
            'Rayen',
            'Maya',
            'Tarek',
            'Farah',
            'Skander',
            'Nada',
            'Jassir',
            'Yasmine',
            'Kais',
        ];

        $studentCounter = 1;
        $parentPointer = 0;

        foreach ($classes as $class) {
            for ($i = 0; $i < 5; $i++) {
                $fName = $studentFirstNames[($studentCounter - 1) % count($studentFirstNames)];
                $parent = $parentNames[$parentPointer % count($parentNames)];
                $lNameFr = explode(' ', $parent)[1];

                $email = 'student' . $studentCounter . '@gmail.com';
                $student = User::updateOrCreate(
                    ['email' => $email],
                    [
                        'first_name' => $fName,
                        'last_name' => $lNameFr,
                        'password' => Hash::make('password123'),
                        'gender' => ($studentCounter % 2 == 0) ? 'male' : 'female',
                        'status' => 'active',
                        'role_id' => $studentRole->id,
                    ]
                );

                // Link Parent
                $student->parents()->syncWithoutDetaching([$parentIds[$parentPointer % count($parentIds)]]);

                StudentProfile::updateOrCreate(
                    ['user_id' => $student->id],
                    [
                        'registration_number' => 'REG-PRIM-' . str_pad($studentCounter, 5, '0', STR_PAD_LEFT),
                        'custom_id' => '2026' . str_pad($studentCounter, 8, '0', STR_PAD_LEFT),
                        'birth_date' => '2019-09-' . str_pad(($i % 28) + 1, 2, '0', STR_PAD_LEFT),
                        'address' => 'Metlaoui, Gafsa',
                    ]
                );

                Enrollment::updateOrCreate(
                    ['student_id' => $student->id, 'academic_year_id' => $academicYearId],
                    ['school_class_id' => $class->id]
                );

                $studentCounter++;
                if ($studentCounter % 2 == 0) {
                    $parentPointer++;
                }
            }
        }
    }
}
