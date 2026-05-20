<?php

namespace App\Models;

use Illuminate\Notifications\DatabaseNotification;

class Notification extends DatabaseNotification
{
    // The DatabaseNotification class already handles the UUID primary key
    // and the json casting of the 'data' attribute.
}
