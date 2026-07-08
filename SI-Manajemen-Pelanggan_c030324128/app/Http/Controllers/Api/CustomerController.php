<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rule;

class CustomerController extends Controller
{
    public function index()
    {
        $customers = User::where('role', 'pelanggan')->latest()->get();

        return response()->json([
            'data' => $customers,
        ]);
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'username' => ['required', 'string', 'max:50', 'unique:users,username'],
            'name' => ['required', 'string', 'max:100'],
            'alamat' => ['required', 'string'],
            'email' => ['required', 'email', 'max:100', 'unique:users,email'],
            'no_hp' => ['required', 'string', 'max:15'],
            'password' => ['required', 'string', 'min:8'],
        ]);

        $validated['password'] = Hash::make($validated['password']);
        $validated['role'] = 'pelanggan';

        $customer = User::create($validated);

        return response()->json([
            'message' => 'Data pelanggan berhasil ditambahkan',
            'data' => $customer,
        ], 201);
    }

    public function show(User $user)
    {
        if ($user->role !== 'pelanggan') {
            return response()->json(['message' => 'Data tidak ditemukan'], 404);
        }

        return response()->json(['data' => $user]);
    }

    public function update(Request $request, User $user)
    {
        if ($user->role !== 'pelanggan') {
            return response()->json(['message' => 'Data tidak ditemukan'], 404);
        }

        $validated = $request->validate([
            'username' => ['nullable', 'string', 'max:50', Rule::unique('users')->ignore($user->id)],
            'name' => ['nullable', 'string', 'max:100'],
            'alamat' => ['nullable', 'string'],
            'email' => ['nullable', 'email', 'max:100', Rule::unique('users')->ignore($user->id)],
            'no_hp' => ['nullable', 'string', 'max:15'],
            'password' => ['nullable', 'string', 'min:8'],
        ]);

        if (! empty($validated['password'])) {
            $validated['password'] = Hash::make($validated['password']);
        }

        $user->fill(array_filter($validated, fn ($value) => $value !== null));
        $user->save();

        return response()->json([
            'message' => 'Data pelanggan berhasil diperbarui',
            'data' => $user->fresh(),
        ]);
    }

    public function destroy(User $user)
    {
        if ($user->role !== 'pelanggan') {
            return response()->json(['message' => 'Data tidak ditemukan'], 404);
        }

        $user->delete();

        return response()->json([
            'message' => 'Data pelanggan berhasil dihapus',
        ]);
    }
}
