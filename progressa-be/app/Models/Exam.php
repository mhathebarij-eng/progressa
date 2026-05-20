<?php

namespace App\Models;

use App\Models\AcademicTerm;
use App\Models\SchoolClass;
use App\Models\Subject;
use App\Traits\AcademicScoping;
use Illuminate\Database\Eloquent\Model;

class Exam extends Model
{
    use AcademicScoping;

    protected $fillable = [
        'title',
        'description',
        'date',
        'start_time',
        'end_time',
        'subject_id',
        'school_class_id',
        'academic_term_id',
        'type',
        'room',
    ];


    protected $casts = [
        'date' => 'date',
    ];

    public function academicTerm()
    {
        return $this->belongsTo(AcademicTerm::class);
    }

    public function subject()
    {
        return $this->belongsTo(Subject::class);
    }

    public function schoolClass()
    {
        return $this->belongsTo(SchoolClass::class);
    }
}
