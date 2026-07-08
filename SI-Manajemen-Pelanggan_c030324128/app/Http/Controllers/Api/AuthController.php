<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rule;

class AuthController extends Controller
{
    public function register(Request $request)
    {
        $validated = $request->validate([
            'username' => ['required', 'string', 'max:50', 'unique:users,username'],
            'name' => ['required', 'string', 'max:100'],
            'alamat' => ['required', 'string'],
            'email' => ['required', 'email', 'max:100', 'unique:users,email'],
            'no_hp' => ['required', 'string', 'max:15'],
            'password' => ['required', 'string', 'min:8', 'confirmed'],
        ]);

        $validated['password'] = Hash::make($validated['password']);
        $validated['role'] = 'pelanggan';
        
        $validated['status_membership'] = 'Nonaktif';
        $validated['jenis_paket'] = null;
        $validated['tanggal_kadaluarsa'] = null;

        $user = User::create($validated);

        return response()->json([
            'message' => 'Pendaftaran berhasil',
            'user' => $user,
        ], 201);
    }

    public function login(Request $request)
    {
        $validated = $request->validate([
            'login' => ['required', 'string'],
            'password' => ['required', 'string'],
        ]);

        $user = User::where('email', $validated['login'])
            ->orWhere('username', $validated['login'])
            ->first();

        if (! $user || ! Hash::check($validated['password'], $user->password)) {
            return response()->json([
                'message' => 'Kredensial tidak valid',
            ], 401);
        }

        if ($user->status_membership === 'Aktif' && $user->tanggal_kadaluarsa && now()->toDateString() > $user->tanggal_kadaluarsa) {
            $user->status_membership = 'Expired';
            $user->save();
        }

        $token = $user->createToken('api-token')->plainTextToken;

        return response()->json([
            'message' => 'Login berhasil',
            'token' => $token,
            'token_type' => 'Bearer',
            'user' => $user,
        ]);
    }

    public function logout(Request $request)
    {
        $request->user()?->tokens()->delete();

        return response()->json([
            'message' => 'Logout berhasil',
        ]);
    }

    public function me(Request $request)
    {
        return response()->json([
            'data' => $request->user(),
        ]);
    }

    public function updateProfile(Request $request)
    {
        $user = $request->user();

        $rules = [
            'username' => ['nullable', 'string', 'max:50', Rule::unique('users')->ignore($user->id)],
            'name' => ['nullable', 'string', 'max:100'],
            'alamat' => ['nullable', 'string'],
            'email' => ['nullable', 'email', 'max:100', Rule::unique('users')->ignore($user->id)],
            'no_hp' => ['nullable', 'string', 'max:15'],
            'password' => ['nullable', 'string', 'min:8', 'confirmed'],
        ];

        if ($user->role === 'admin') {
            $rules['status_membership'] = ['nullable', 'string', 'in:Aktif,Nonaktif,Expired'];
            $rules['jenis_paket'] = ['nullable', 'string'];
            $rules['tanggal_kadaluarsa'] = ['nullable', 'date'];
        }

        $validated = $request->validate($rules);

        if (! empty($validated['password'])) {
            $validated['password'] = Hash::make($validated['password']);
        }

        $user->fill(array_filter($validated, fn ($value) => $value !== null));
        $user->save();

        return response()->json([
            'message' => 'Profil berhasil diperbarui',
            'data' => $user->fresh(),
        ]);
    }

    public function index(Request $request)
    {
        if ($request->user()->role !== 'admin') {
            return response()->json(['message' => 'Akses ditolak.'], 403);
        }

        $customers = User::where('role', 'pelanggan')->get();

        return response()->json([
            'data' => $customers
        ]);
    }

    public function store(Request $request)
    {
        if ($request->user()->role !== 'admin') {
            return response()->json(['message' => 'Akses ditolak.'], 403);
        }

        $validated = $request->validate([
            'username' => ['required', 'string', 'max:50', 'unique:users,username'],
            'name' => ['required', 'string', 'max:100'],
            'alamat' => ['required', 'string'],
            'email' => ['required', 'email', 'max:100', 'unique:users,email'],
            'no_hp' => ['required', 'string', 'max:15'],
            'password' => ['nullable', 'string', 'min:6'], // Dibuat nullable agar admin bisa melewati
        ]);

        // Jika admin tidak memasukkan password, beri default "password123"
        $pwd = !empty($validated['password']) ? $validated['password'] : 'password123';
        $validated['password'] = Hash::make($pwd);
        
        $validated['role'] = 'pelanggan';
        $validated['status_membership'] = 'Nonaktif';

        $user = User::create($validated);

        // PERBAIKAN: Bungkus kembalian API ke dalam key "data" agar sesuai dengan service Flutter
        return response()->json(['data' => $user], 201);
    }

    public function update(Request $request, $id)
    {
        if ($request->user()->role !== 'admin') {
            return response()->json(['message' => 'Akses ditolak.'], 403);
        }

        $user = User::findOrFail($id);

        $validated = $request->validate([
            'username' => ['nullable', 'string', 'max:50', Rule::unique('users')->ignore($user->id)],
            'name' => ['nullable', 'string', 'max:100'],
            'alamat' => ['nullable', 'string'],
            'email' => ['nullable', 'email', 'max:100', Rule::unique('users')->ignore($user->id)],
            'no_hp' => ['nullable', 'string', 'max:15'],
            'password' => ['nullable', 'string', 'min:6'], // Tambahkan ini agar bisa ubah password
            'status_membership' => ['nullable', 'string', 'in:Aktif,Nonaktif,Expired'],
            'jenis_paket' => ['nullable', 'string'],
            'tanggal_kadaluarsa' => ['nullable', 'date'],
        ]);

        if (! empty($validated['password'])) {
            $validated['password'] = Hash::make($validated['password']);
        }

        $user->fill(array_filter($validated, fn ($value) => $value !== null));
        $user->save();

        // PERBAIKAN: Bungkus kembalian API ke dalam key "data"
        return response()->json(['data' => $user]);
    }

    public function destroy(Request $request, $id)
    {
        if ($request->user()->role !== 'admin') {
            return response()->json(['message' => 'Akses ditolak.'], 403);
        }

        $user = User::findOrFail($id);
        $user->delete();

        return response()->json(['message' => 'Data anggota berhasil dihapus']);
    }
}