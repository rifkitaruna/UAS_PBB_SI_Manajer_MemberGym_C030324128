<?php

namespace App\Models;

// use Illuminate\Contracts\Auth\MustVerifyEmail;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens, HasFactory, Notifiable;

    /**
     * Properti $fillable menentukan kolom mana saja yang boleh diisi
     * secara massal melalui AuthController (User::create / $user->fill).
     */
    protected $fillable = [
        'username',
        'name',
        'alamat',
        'email',
        'no_hp',
        'password',
        'role',
        'status_membership',
        'jenis_paket',
        'tanggal_kadaluarsa',
    ];

    /**
     * Kolom yang harus disembunyikan saat data dikonversi ke JSON (Response API).
     */
    protected $hidden = [
        'password',
        'remember_token',
    ];

    /**
     * Mengonversi tipe data kolom secara otomatis saat diakses dari database.
     */
    protected $casts = [
        'email_verified_at' => 'datetime',
        'password' => 'hashed',
        'tanggal_kadaluarsa' => 'date', // Otomatis menjadi objek Carbon/Date di Laravel
    ];
}