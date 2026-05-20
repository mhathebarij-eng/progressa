<?php

namespace App\Models;

use App\Traits\AcademicScoping;
use Illuminate\Database\Eloquent\Model;

class Attendance extends Model
{
    use AcademicScoping;

    protected $table = 'attendance';

    protected $fillable = ['student_id', 'date', 'status', 'session', 'reason', 'justification_path', 'is_justified', 'academic_term_id', 'school_class_id'];

    public function academicTerm()
    {
        return $this->belongsTo(AcademicTerm::class);
    }

    public function student()
    {
        return $this->belongsTo(User::class, 'student_id');
    }

    public function schoolClass()
    {
        return $this->belongsTo(SchoolClass::class);
    }
}
