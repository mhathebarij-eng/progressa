@component('mail::message')
# Authentification à deux facteurs

Bonjour,

Utilisez le code ci-dessous pour confirmer votre identité sur Progressa. Ce code est valable pendant 15 minutes.

@component('mail::panel')
# {{ $code }}
@endcomponent

Si vous n'avez pas demandé ce code, vous pouvez ignorer cet e-mail en toute sécurité.

Cordialement,<br>
L'équipe {{ config('app.name') }}
@endcomponent
