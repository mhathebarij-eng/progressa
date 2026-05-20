<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Progressa Notification</title>
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Cairo:wght@400;600;700&display=swap');
        
        body {
            font-family: 'Cairo', sans-serif;
            background-color: #FAFAFA;
            margin: 0;
            padding: 0;
            color: #71717A;
            line-height: 1.6;
        }

        .container {
            max-width: 600px;
            margin: 0 auto;
            padding: 20px;
        }

        .header {
            text-align: center;
            padding: 20px 0;
        }

        .logo {
            font-size: 24px;
            font-weight: 700;
            color: #2563EB; /* Blue 600 */
            text-decoration: none;
        }

        .card {
            background-color: #FFFFFF;
            border: 1px solid #E4E4E7; /* Zinc 200 */
            border-radius: 16px;
            padding: 32px;
            box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.05);
        }

        .greeting {
            font-size: 20px;
            font-weight: 700;
            color: #18181B; /* Zinc 900 */
            margin-bottom: 16px;
        }

        .content {
            margin-bottom: 24px;
            color: #52525B; /* Zinc 600 */
        }

        .button {
            display: inline-block;
            background-color: #2563EB;
            color: #FFFFFF;
            padding: 12px 24px;
            border-radius: 12px;
            text-decoration: none;
            font-weight: 600;
            margin-top: 16px;
            text-align: center;
        }

        .footer {
            text-align: center;
            margin-top: 24px;
            font-size: 12px;
            color: #A1A1AA; /* Zinc 400 */
        }
        
        /* RTL Support for Arabic */
        [dir="rtl"] {
            text-align: right;
        }
        
        [dir="rtl"] .header, [dir="rtl"] .footer {
            text-align: center;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <a href="{{ config('app.url') }}" class="logo">Progressa</a>
        </div>
        
        <div class="card">
            @yield('content')
        </div>

        <div class="footer">
            &copy; {{ date('Y') }} Progressa. All rights reserved.<br>
            <a href="#" style="color: #2563EB; text-decoration: none;">Privacy Policy</a> | <a href="#" style="color: #2563EB; text-decoration: none;">Support</a>
        </div>
    </div>
</body>
</html>
