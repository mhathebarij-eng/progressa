<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        DB::statement('SET FOREIGN_KEY_CHECKS=0;');

        $this->call([
            RoleSeeder::class,
            AcademicPeriodSeeder::class,
            SubjectSeeder::class,
            ClassSeeder::class,
            UserSeeder::class,
            TimetableSeeder::class,
            ExamSeeder::class,
            GradeSeeder::class,
            AttendanceSeeder::class,
            AnnouncementSeeder::class,
            MessageSeeder::class,
            NotificationSeeder::class,
        ]);

        DB::statement('SET FOREIGN_KEY_CHECKS=1;');
    }
}
