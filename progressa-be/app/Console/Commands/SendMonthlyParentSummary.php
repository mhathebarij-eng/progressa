<?php

namespace App\Console\Commands;

use App\Mail\MonthlySummaryMail;
use App\Models\Attendance;
use App\Models\Grade;
use App\Models\User;
use Carbon\Carbon;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Mail;

class SendMonthlyParentSummary extends Command
{
    /**
     * The name and signature of the console command.
     *
     * @var string
     */
    protected $signature = 'app:send-monthly-parent-summary';

    /**
     * The console command description.
     *
     * @var string
     */
    protected $description = 'Sends a monthly academic summary email to parents for all their children.';

    /**
     * Execute the console command.
     */
    public function handle()
    {
        $lastMonth = Carbon::now()->subMonth();
        $startDate = $lastMonth->copy()->startOfMonth();
        $endDate = $lastMonth->copy()->endOfMonth();
        $monthName = $lastMonth->translatedFormat('F Y');

        $this->info("Starting to send monthly summaries for $monthName...");

        // Fetch all users with the 'parent' role
        $parents = User::whereHas('role', function ($query) {
            $query->where('slug', 'parent');
        })->get();

        foreach ($parents as $parent) {
            $childrenData = [];
            $children = $parent->children;

            if ($children->isEmpty()) {
                continue;
            }

            foreach ($children as $child) {
                // Get attendance stats for the month
                $attendanceStats = Attendance::where('student_id', $child->id)
                    ->whereBetween('date', [$startDate, $endDate])
                    ->selectRaw('status, count(*) as count')
                    ->groupBy('status')
                    ->pluck('count', 'status')
                    ->toArray();

                // Get new grades for the month
                $recentGrades = Grade::with('subject')
                    ->where('student_id', $child->id)
                    ->whereBetween('created_at', [$startDate, $endDate])
                    ->get();

                $childrenData[] = [
                    'student' => $child,
                    'attendance' => [
                        'absent' => $attendanceStats['absent'] ?? 0,
                        'late' => $attendanceStats['late'] ?? 0,
                    ],
                    'recent_grades' => $recentGrades,
                ];
            }

            // Send email
            Mail::to($parent->email)->send(new MonthlySummaryMail($parent, $monthName, $childrenData));
            
            $this->line("Sent summary to: {$parent->email}");
        }

        $this->info('All monthly summaries have been sent successfully.');
    }
}
