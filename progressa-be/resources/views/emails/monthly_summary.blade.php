@extends('emails.layouts.main')

@section('content')
<div class="greeting">Bonjour {{ $parent->first_name }},</div>

<div class="content">
    <p>Voici le résumé mensuel pour le mois de <strong>{{ $monthName }}</strong> concernant le suivi scolaire de vos enfants.</p>

    @foreach($childrenData as $data)
        <div style="margin-top: 32px; padding-top: 24px; border-top: 1px solid #E4E4E7;">
            <h3 style="color: #18181B; margin-bottom: 16px;">
                Suivi de {{ $data['student']->first_name }} {{ $data['student']->last_name }}
            </h3>

            <!-- Attendance Section -->
            <div style="background-color: #F8FAFC; padding: 16px; border-radius: 12px; margin-bottom: 20px;">
                <h4 style="margin-top: 0; color: #334155; font-size: 14px; text-transform: uppercase; letter-spacing: 0.05em;">Assiduité</h4>
                <table style="width: 100%; border-collapse: collapse;">
                    <tr>
                        <td style="padding: 8px 0; color: #64748B;">Absences</td>
                        <td style="padding: 8px 0; text-align: right; font-weight: 700; color: #EF4444;">{{ $data['attendance']['absent'] }}</td>
                    </tr>
                    <tr>
                        <td style="padding: 8px 0; color: #64748B;">Retards</td>
                        <td style="padding: 8px 0; text-align: right; font-weight: 700; color: #F59E0B;">{{ $data['attendance']['late'] }}</td>
                    </tr>
                </table>
            </div>

            <!-- Grades Section -->
            @if($data['recent_grades']->count() > 0)
                <div style="margin-bottom: 16px;">
                    <h4 style="color: #334155; font-size: 14px; text-transform: uppercase; letter-spacing: 0.05em;">Nouvelles Notes</h4>
                    @foreach($data['recent_grades'] as $grade)
                        <div style="display: flex; justify-content: space-between; align-items: center; padding: 12px; background-color: #FFFFFF; border: 1px solid #F1F5F9; border-radius: 8px; margin-bottom: 8px;">
                            <div style="line-height: 1.2;">
                                <div style="font-weight: 600; color: #1E293B;">{{ $grade->subject->name }}</div>
                                <div style="font-size: 12px; color: #64748B;">{{ $grade->description ?? 'Évaluation' }}</div>
                            </div>
                            <div style="font-size: 18px; font-weight: 700; color: #2563EB;">
                                {{ number_format($grade->score, 2) }}
                            </div>
                        </div>
                    @endforeach
                </div>
            @endif
        </div>
    @endforeach

    <p style="margin-top: 32px;">Vous pouvez consulter plus de détails en vous connectant à l'application Progressa.</p>

    <div style="text-align: center;">
        <a href="{{ config('app.url') }}" class="button">Ouvrir Progressa</a>
    </div>
</div>
@endsection
