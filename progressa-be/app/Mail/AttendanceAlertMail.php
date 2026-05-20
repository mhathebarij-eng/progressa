<?php

namespace App\Mail;

use App\Models\Attendance;
use App\Models\User;
use Illuminate\Bus\Queueable;
use Illuminate\Mail\Mailable;
use Illuminate\Mail\Mailables\Content;
use Illuminate\Mail\Mailables\Envelope;
use Illuminate\Queue\SerializesModels;

class AttendanceAlertMail extends Mailable
{
    use Queueable, SerializesModels;

    public function __construct(
        public User $parent,
        public Attendance $attendance,
        public string $justificationUrl
    ) {}

    public function envelope(): Envelope
    {
        return new Envelope(
            subject: 'Attendance Alert',
        );
    }

    public function content(): Content
    {
        return new Content(
            view: 'emails.attendance.alert',
        );
    }

    public function attachments(): array
    {
        return [];
    }
}
