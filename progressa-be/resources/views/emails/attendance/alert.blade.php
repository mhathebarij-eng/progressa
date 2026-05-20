@extends('emails.layouts.main')

@section('content')
    <div class="greeting">
        {{ __('emails.attendance.greeting', ['name' => $parent->first_name]) }}
    </div>

    <div class="content">
        <p>{{ __('emails.attendance.intro', ['student' => $attendance->student->first_name]) }}</p>
        
        <div style="background-color: #FEF2F2; border: 1px solid #FECACA; border-radius: 12px; padding: 16px; margin: 16px 0;">
            <p style="margin: 0; color: #991B1B; font-weight: 600;">
                {{ __('emails.attendance.details_title') }}
            </p>
            <ul style="margin: 8px 0 0 0; padding-left: 20px; color: #7F1D1D;">
                <li><strong>{{ __('emails.attendance.date') }}:</strong> {{ $attendance->date }}</li>
                <li><strong>{{ __('emails.attendance.session') }}:</strong> {{ $attendance->session }}</li>
                <li><strong>{{ __('emails.attendance.status') }}:</strong> {{ $attendance->status }}</li>
            </ul>
        </div>
        
        <p>{{ __('emails.attendance.action_required') }}</p>

        <div style="text-align: center;">
            <a href="{{ $justificationUrl }}" class="button">{{ __('emails.attendance.action') }}</a>
        </div>
    </div>
@endsection
