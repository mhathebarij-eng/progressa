<?php

namespace App\Traits;

use App\Models\AcademicTerm;
use App\Models\AcademicYear;
use Illuminate\Database\Eloquent\Builder;

trait AcademicScoping
{
    public static function bootAcademicScoping()
    {
        static::creating(function ($model) {
            // Set Academic Year if applicable
            if (in_array('academic_year_id', $model->getFillable()) && ! $model->academic_year_id) {
                $model->academic_year_id = AcademicYear::where('is_current', true)->first()?->id;
            }

            // Set Academic Term if applicable
            if (in_array('academic_term_id', $model->getFillable()) && ! $model->academic_term_id) {
                $model->academic_term_id = AcademicTerm::where('is_current', true)->first()?->id;
            }
        });

        static::addGlobalScope('academic_period', function (Builder $builder) {
            // Only scope if we aren't explicitly asking for all periods (e.g., in reports)
            if (request()->has('all_periods')) {
                return;
            }

            $model = $builder->getModel();

            if (in_array('academic_year_id', $model->getFillable())) {
                $activeYear = AcademicYear::where('is_current', true)->first();
                if ($activeYear) {
                    $builder->where('academic_year_id', $activeYear->id);
                }
            }

            if (in_array('academic_term_id', $model->getFillable())) {
                $activeTerm = AcademicTerm::where('is_current', true)->first();
                if ($activeTerm) {
                    $builder->where('academic_term_id', $activeTerm->id);
                }
            }
        });
    }
}
