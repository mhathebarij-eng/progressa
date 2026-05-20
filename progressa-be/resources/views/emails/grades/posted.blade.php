@extends('emails.layouts.main')

@section('content')
    <div class="greeting">
        {{ __('emails.grade.greeting', ['name' => $student->first_name]) }}
    </div>

    <div class="content">
        <p>{{ __('emails.grade.intro', ['subject' => $grade->exam->subject->name]) }}</p>
        
        <div style="background-color: #F4F4F5; border-radius: 12px; padding: 16px; margin: 16px 0; text-align: center;">
            <p style="font-size: 14px; margin: 0; color: #71717A;">{{ $grade->exam->title }}</p>
            <p style="font-size: 32px; font-weight: 700; color: #2563EB; margin: 8px 0;">
                {{ $grade->score }}<span style="font-size: 16px; color: #A1A1AA;">/20</span>
            </p>
            @if($grade->comments)
                <p style="font-size: 14px; margin: 0; color: #52525B; font-style: italic;">"{{ $grade->comments }}"</p>
            @endif
        </div>
        
        <div style="text-align: center;">
            <a href="{{ $viewUrl }}" class="button">{{ __('emails.grade.action') }}</a>
        </div>
    </div>
@endsection
