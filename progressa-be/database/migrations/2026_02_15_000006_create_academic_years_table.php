<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('academic_years', function (Blueprint $row) {
            $row->id();
            $row->string('year'); // e.g., 2025-2026
            $row->date('start_date');
            $row->date('end_date');
            $row->boolean('is_current')->default(false);
            $row->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('academic_years');
    }
};
