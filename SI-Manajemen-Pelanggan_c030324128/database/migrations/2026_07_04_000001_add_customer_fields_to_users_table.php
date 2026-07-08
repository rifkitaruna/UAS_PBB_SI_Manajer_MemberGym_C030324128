<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            if (! Schema::hasColumn('users', 'username')) {
                $table->string('username')->unique()->after('id');
            }

            if (! Schema::hasColumn('users', 'alamat')) {
                $table->text('alamat')->nullable()->after('name');
            }

            if (! Schema::hasColumn('users', 'no_hp')) {
                $table->string('no_hp', 15)->nullable()->after('email');
            }

            if (! Schema::hasColumn('users', 'role')) {
                $table->enum('role', ['admin', 'pelanggan'])->default('pelanggan')->after('password');
            }

            if (! Schema::hasColumn('users', 'tanggal_daftar')) {
                $table->timestamp('tanggal_daftar')->nullable()->useCurrent()->after('role');
            }
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            if (Schema::hasColumn('users', 'username')) {
                $table->dropColumn('username');
            }

            if (Schema::hasColumn('users', 'alamat')) {
                $table->dropColumn('alamat');
            }

            if (Schema::hasColumn('users', 'no_hp')) {
                $table->dropColumn('no_hp');
            }

            if (Schema::hasColumn('users', 'role')) {
                $table->dropColumn('role');
            }

            if (Schema::hasColumn('users', 'tanggal_daftar')) {
                $table->dropColumn('tanggal_daftar');
            }
        });
    }
};
