<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class UserManagementTest extends TestCase
{
    use RefreshDatabase;

    protected User $admin;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(\Database\Seeders\RoleSeeder::class);

        $this->admin = User::create([
            'first_name' => 'Admin',
            'last_name' => 'Test',
            'email' => 'admin-mgmt@test.com',
            'password' => \Illuminate\Support\Facades\Hash::make('password12'),
            'role_id' => \App\Models\Role::where('slug', 'admin')->first()->id,
        ]);
    }

    public function test_admin_can_create_student_with_custom_id(): void
    {
        $response = $this->actingAs($this->admin)->postJson('/api/users', [
            'name' => 'Jean Dupont',
            'email' => 'jean.student@test.com',
            'password' => 'password12',
            'role' => 'student',
            'parents' => [],
            'children' => [],
            'custom_id' => '123456789012',
            'birth_date' => '2010-05-15',
        ]);

        $response->assertStatus(201);
        $this->assertDatabaseHas('users', ['email' => 'jean.student@test.com']);
        $this->assertDatabaseHas('student_profiles', [
            'custom_id' => '123456789012',
            'birth_date' => '2010-05-15',
        ]);
    }

    public function test_admin_can_create_teacher_without_student_profile(): void
    {
        $response = $this->actingAs($this->admin)->postJson('/api/users', [
            'name' => 'Marie Curie',
            'email' => 'marie.teacher@test.com',
            'password' => 'password12',
            'role' => 'teacher',
            'parents' => [],
            'children' => [],
        ]);

        $response->assertStatus(201);
        $this->assertDatabaseHas('users', ['email' => 'marie.teacher@test.com']);
        $this->assertDatabaseMissing('student_profiles', [
            'user_id' => $response->json('id'),
        ]);
    }
}
