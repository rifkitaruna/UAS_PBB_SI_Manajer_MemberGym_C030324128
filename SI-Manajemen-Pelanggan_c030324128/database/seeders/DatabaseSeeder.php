<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    use WithoutModelEvents;

    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        User::factory()->create([
            'username' => 'admin1',
            'name' => 'Admin Satu',
            'alamat' => 'Jl. Admin 1',
            'email' => 'admin1@example.com',
            'no_hp' => '081111111111',
            'password' => bcrypt('admin12345'),
            'role' => 'admin',
        ]);
    }
}
