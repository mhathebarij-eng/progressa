@extends('emails.layouts.main')

@section('content')
    <div class="greeting">
        {{ __('emails.welcome.greeting', ['name' => $user->first_name]) }}
    </div>

    <div class="content">
        <p>{{ __('emails.welcome.intro') }}</p>
        <p>{{ __('emails.welcome.body') }}</p>
        
        <div style="text-align: center;">
            <a href="{{ $loginUrl }}" class="button">{{ __('emails.welcome.action') }}</a>
        </div>
        
        <p style="margin-top: 24px;">
            {{ __('emails.welcome.credentials_intro') }}<br>
            <strong>Email:</strong> {{ $user->email }}<br>
            <strong>Password:</strong> {{ $password }}
        </p>
    </div>
@endsection
