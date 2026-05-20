<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class CommunicationTest extends TestCase
{
    use RefreshDatabase;

    protected $admin;

    protected $teacher;

    protected $parent;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(\Database\Seeders\RoleSeeder::class);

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

        $this->parent = \App\Models\User::create([
            'first_name' => 'Parent',
            'last_name' => 'User',
            'email' => 'parent@school.com',
            'password' => \Illuminate\Support\Facades\Hash::make('password'),
            'role_id' => \App\Models\Role::where('slug', 'parent')->first()->id,
        ]);
    }

    public function test_user_can_send_message(): void
    {
        $response = $this->actingAs($this->teacher)->postJson('/api/messages', [
            'recipient_id' => $this->parent->id,
            'body' => 'Hello, your child is doing great!',
        ]);

        $response->assertStatus(201);
        $this->assertDatabaseHas('messages', ['body' => 'Hello, your child is doing great!']);
        $this->assertDatabaseHas('conversations', ['user_one_id' => min($this->teacher->id, $this->parent->id)]);
    }

    public function test_user_can_get_conversations(): void
    {
        // Send a message first
        $this->actingAs($this->teacher)->postJson('/api/messages', [
            'recipient_id' => $this->parent->id,
            'body' => 'Test message',
        ]);

        $response = $this->actingAs($this->parent)->getJson('/api/conversations');

        $response->assertStatus(200)->assertJsonCount(1);
    }

    public function test_admin_can_create_announcement(): void
    {
        $response = $this->actingAs($this->admin)->postJson('/api/announcements', [
            'title' => 'School Holiday',
            'body' => 'Monday is a holiday.',
        ]);

        $response->assertStatus(201);
        $this->assertDatabaseHas('announcements', ['title' => 'School Holiday']);
    }

    public function test_anyone_can_view_announcements(): void
    {
        \App\Models\Announcement::create([
            'title' => 'General News',
            'body' => 'Something happened.',
            'user_id' => $this->admin->id,
        ]);

        $response = $this->actingAs($this->parent)->getJson('/api/announcements');

        $response->assertStatus(200)->assertJsonCount(1);
    }
}
