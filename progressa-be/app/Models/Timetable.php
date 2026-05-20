<?php

namespace App\Models;

use App\Traits\AcademicScoping;
use Illuminate\Database\Eloquent\Model;

class Timetable extends Model
{
    use AcademicScoping;

    protected $fillable = [
        'day_of_week',
        'start_time',
        'end_time',
        'school_class_id',
        'subject_id',
        'user_id',
        'room',
        'academic_term_id',
    ];

    public function academicTerm()
    {
        return $this->belongsTo(AcademicTerm::class);
    }

    public function schoolClass()
    {
        return $this->belongsTo(SchoolClass::class);
    }

    public function subject()
    {
        return $this->belongsTo(Subject::class);
    }

    public function teacher()
    {
        return $this->belongsTo(User::class, 'user_id');
    }
}
