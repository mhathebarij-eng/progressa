<?php

namespace Database\Seeders;

use App\Models\Role;
use Illuminate\Database\Seeder;

class RoleSeeder extends Seeder
{
    public function run(): void
    {
        $roles = [
            ['name' => 'Administrateur', 'slug' => 'admin', 'created_at' => now(), 'updated_at' => now()],
            ['name' => 'Enseignant', 'slug' => 'teacher', 'created_at' => now(), 'updated_at' => now()],
            ['name' => 'Étudiant', 'slug' => 'student', 'created_at' => now(), 'updated_at' => now()],
            ['name' => 'Parent', 'slug' => 'parent', 'created_at' => now(), 'updated_at' => now()],
        ];

        foreach ($roles as $roleData) {
            Role::updateOrCreate(['slug' => $roleData['slug']], $roleData);
        }
    }
}
