<?php

namespace App\Models;

use App\Traits\AcademicScoping;
use Illuminate\Database\Eloquent\Model;

class Enrollment extends Model
{
    use AcademicScoping;

    protected $fillable = ['student_id', 'school_class_id', 'academic_year_id'];

    public function user()
    {
        return $this->belongsTo(User::class, 'student_id');
    }

    public function academicYear()
    {
        return $this->belongsTo(AcademicYear::class);
    }

    public function schoolClass()
    {
        return $this->belongsTo(SchoolClass::class);
    }
}
