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
        Schema::create('announcements', function (Blueprint $table) {
            $table->id();
            $table->string('title');
            $table->text('body');
            $table->string('type')->default('special'); // From enhance
            $table->dateTime('start_date')->nullable(); // From enhance
            $table->dateTime('end_date')->nullable(); // From enhance
            $table->string('priority')->default('normal'); // From enhance
            $table->foreignId('user_id')->constrained()->onDelete('cascade'); // Author
            $table->foreignId('school_class_id')->nullable()->constrained()->onDelete('cascade');
            $table->nullableMorphs('announcable'); // From enhance
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('announcements');
    }
};
