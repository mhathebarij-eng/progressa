<?php

namespace App\Mail;

use App\Models\Grade;
use App\Models\User;
use Illuminate\Bus\Queueable;
use Illuminate\Mail\Mailable;
use Illuminate\Mail\Mailables\Content;
use Illuminate\Mail\Mailables\Envelope;
use Illuminate\Queue\SerializesModels;

class GradePostedMail extends Mailable
{
    use Queueable, SerializesModels;

    public function __construct(
        public User $student,
        public Grade $grade,
        public string $viewUrl
    ) {}

    public function envelope(): Envelope
    {
        return new Envelope(
            subject: 'New Grade Posted',
        );
    }

    public function content(): Content
    {
        return new Content(
            view: 'emails.grades.posted',
        );
    }

    public function attachments(): array
    {
        return [];
    }
}
