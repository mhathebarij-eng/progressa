<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use App\Models\AcademicTerm;
use App\Models\AcademicYear;

class SchoolClass extends Model
{
    protected $fillable = ['name', 'slug', 'description', 'academic_year_id'];


    public function academicYear()
    {
        return $this->belongsTo(AcademicYear::class);
    }

    public function enrollments()
    {
        return $this->hasMany(Enrollment::class);
    }

    public function students()
    {
        return $this->hasManyThrough(User::class, Enrollment::class, 'school_class_id', 'id', 'id', 'student_id');
    }
}
