<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class ParentProfile extends Model
{
    use HasFactory;


    protected $fillable = [
        'user_id',
        'father_name',
        'mother_name',
        'father_cin',
        'mother_cin',
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }
}
