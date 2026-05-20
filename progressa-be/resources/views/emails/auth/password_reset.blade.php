@extends('emails.layouts.main')

@section('content')
    <div class="greeting">
        {{ __('emails.password_reset.greeting') }}
    </div>

    <div class="content">
        <p>{{ __('emails.password_reset.intro') }}</p>
        
        <div style="background-color: #F4F4F5; border-radius: 12px; padding: 24px; margin: 24px 0; text-align: center;">
            <p style="font-size: 14px; margin: 0; color: #71717A; text-transform: uppercase; letter-spacing: 1px;">
                {{ __('emails.password_reset.code_label') }}
            </p>
            <p style="font-size: 48px; font-weight: 700; color: #2563EB; margin: 8px 0; letter-spacing: 8px;">
                {{ $code }}
            </p>
        </div>
        
        <p>{{ __('emails.password_reset.instruction') }}</p>
        <p style="font-size: 12px; color: #A1A1AA;">{{ __('emails.password_reset.expiry') }}</p>
    </div>
@endsection
