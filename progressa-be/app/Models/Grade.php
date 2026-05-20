<?php

namespace App\Models;

use App\Traits\AcademicScoping;
use Illuminate\Database\Eloquent\Model;

class Grade extends Model
{
    use AcademicScoping;


    protected $fillable = ['student_id', 'subject_id', 'teacher_id', 'score', 'comments', 'school_class_id', 'academic_term_id', 'description', 'exam_id'];

    public function academicTerm()
    {
        return $this->belongsTo(AcademicTerm::class);
    }

    public function student()
    {
        return $this->belongsTo(User::class, 'student_id');
    }

    public function subject()
    {
        return $this->belongsTo(Subject::class);
    }

    public function teacher()
    {
        return $this->belongsTo(User::class, 'teacher_id');
    }

    public function schoolClass()
    {
        return $this->belongsTo(SchoolClass::class);
    }

    public function exam()
    {
        return $this->belongsTo(Exam::class);
    }
}
