<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class CustomerApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_customer_can_register(): void
    {
        $response = $this->postJson('/api/register', [
            'username' => 'johndoe',
            'name' => 'John Doe',
            'alamat' => 'Jl. Merdeka 1',
            'email' => 'john@example.com',
            'no_hp' => '081234567890',
            'password' => 'password123',
            'password_confirmation' => 'password123',
        ]);

        $response->assertCreated();
        $this->assertDatabaseHas('users', [
            'username' => 'johndoe',
            'email' => 'john@example.com',
            'role' => 'pelanggan',
        ]);
    }

    public function test_customer_can_login_and_view_profile(): void
    {
        User::create([
            'username' => 'johndoe',
            'name' => 'John Doe',
            'alamat' => 'Jl. Merdeka 1',
            'email' => 'john@example.com',
            'no_hp' => '081234567890',
            'password' => 'password123',
            'role' => 'pelanggan',
        ]);

        $response = $this->postJson('/api/login', [
            'login' => 'john@example.com',
            'password' => 'password123',
        ]);

        $response->assertOk();
        $response->assertJsonPath('user.email', 'john@example.com');
        $response->assertJsonStructure(['token', 'token_type']);

        $token = $response->json('token');

        $profile = $this->withHeader('Authorization', 'Bearer '.$token)->getJson('/api/me');
        $profile->assertOk();
        $profile->assertJsonPath('data.email', 'john@example.com');
    }

    public function test_admin_can_list_customers(): void
    {
        $admin = User::create([
            'username' => 'admin',
            'name' => 'Admin',
            'alamat' => 'Jl. Admin',
            'email' => 'admin@example.com',
            'no_hp' => '081111111111',
            'password' => 'password123',
            'role' => 'admin',
        ]);

        User::create([
            'username' => 'customer1',
            'name' => 'Customer One',
            'alamat' => 'Jl. Customer',
            'email' => 'customer@example.com',
            'no_hp' => '082222222222',
            'password' => 'password123',
            'role' => 'pelanggan',
        ]);

        $adminToken = $admin->createToken('admin-token')->plainTextToken;

        $response = $this->withHeader('Authorization', 'Bearer '.$adminToken)->getJson('/api/customers');

        $response->assertOk();
        $response->assertJsonCount(1, 'data');
        $response->assertJsonPath('data.0.username', 'customer1');
    }
}
