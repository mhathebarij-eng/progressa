<?php

namespace Tests\Feature;

use App\Models\AcademicYear;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class SchoolTest extends TestCase
{
    use RefreshDatabase;

    protected $admin;

    protected $teacher;

    protected $student;

    protected AcademicYear $academicYear;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(\Database\Seeders\RoleSeeder::class);

        $this->academicYear = AcademicYear::create([
            'year' => '2025-2026',
            'start_date' => '2025-09-01',
            'end_date' => '2026-06-30',
            'is_current' => true,
        ]);

        $this->admin = \App\Models\User::create([
            'first_name' => 'Admin',
            'last_name' => 'User',
            'email' => 'admin@school.com',
            'password' => \Illuminate\Support\Facades\Hash::make('password'),
            'role_id' => \App\Models\Role::where('slug', 'admin')->first()->id,
        ]);

        $this->teacher = \App\Models\User::create([
            'first_name' => 'Teacher',
            'last_name' => 'User',
            'email' => 'teacher@school.com',
            'password' => \Illuminate\Support\Facades\Hash::make('password'),
            'role_id' => \App\Models\Role::where('slug', 'teacher')->first()->id,
        ]);

        $this->student = \App\Models\User::create([
            'first_name' => 'Student',
            'last_name' => 'User',
            'email' => 'student@school.com',
            'password' => \Illuminate\Support\Facades\Hash::make('password'),
            'role_id' => \App\Models\Role::where('slug', 'student')->first()->id,
        ]);
    }

    public function test_admin_can_create_class(): void
    {
        $response = $this->actingAs($this->admin)->postJson('/api/classes', [
            'name' => 'Grade 10 - Science',
            'description' => 'Advanced Science Class',
            'academic_year_id' => $this->academicYear->id,
        ]);

        $response->assertStatus(201);
        $this->assertDatabaseHas('school_classes', ['name' => 'Grade 10 - Science']);
    }

    public function test_admin_can_create_subject(): void
    {
        $response = $this->actingAs($this->admin)->postJson('/api/subjects', [
            'name' => 'Physics',
            'code' => 'PHY-101',
        ]);

        $response->assertStatus(201);
        $this->assertDatabaseHas('subjects', ['name' => 'Physics']);
    }

    public function test_teacher_can_record_grade(): void
    {
        $subject = \App\Models\Subject::create(['name' => 'Math', 'slug' => 'math']);

        $response = $this->actingAs($this->teacher)->postJson('/api/grades', [
            'student_id' => $this->student->id,
            'subject_id' => $subject->id,
            'score' => 16.5,
            'comments' => 'Well done!',
        ]);

        $response->assertStatus(201);
        $this->assertDatabaseHas('grades', ['score' => 16.5]);
    }

    public function test_teacher_can_record_absence(): void
    {
        $response = $this->actingAs($this->teacher)->postJson('/api/attendance', [
            'student_id' => $this->student->id,
            'date' => now()->toDateString(),
            'status' => 'absent',
            'session' => 'Morning',
            'reason' => 'Sick leave',
            'is_justified' => true,
        ]);

        $response->assertStatus(201);
        $this->assertDatabaseHas('attendance', ['reason' => 'Sick leave']);
    }
}
