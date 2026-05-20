# Progressa: Project Feature Summary

This document provides a consolidated overview of all features currently implemented in the Progressa ecosystem.

## 🔑 Authentication & Security
### Backend (Laravel)
- **Multi-Role System**: Dedicated logic for Admins, Teachers, Students, and Parents.
- **Two-Factor Authentication (2FA)**: Email-based verification codes with expiration (15m).
- **Secure QR Login**: 
    - Token generation (15m expiration).
    - Student-to-Parent QR generation requiring CIN verification.
    - Strict relationship enforcement (students can only generate QR for their own parents).
- **Password Recovery**: Forgot/Reset flow with secure tokens.
- **Role-Based Access Control (RBAC)**: Fine-grained permissions for all API endpoints.

### Frontend (Flutter)
- **Unified Login**: Smart redirection based on role.
- **2FA Flow**: Seamless code entry with auto-focus.
- **QR Scanner & Generator**: Native camera integration for lightning-fast logins.
- **Premium CIN Verification**: Modal-based sheet with real-time loading and error feedback 🛡️.

---

## 📅 Academic Management
### Backend (Laravel)
- **School Structure**: Management of Classes, Subjects, and Enrollments.
- **Timetables**: 
    - Full schedule management.
    - "Next Session" logic for real-time dashboard updates.
- **Performance Tracking**:
    - Grade management (Single & **Bulk actions for Teachers**).
    - Attendance tracking (Daily & **Bulk actions for Teachers**).
- **Exams**: Scheduling and automated result linking.
- **Academic Scoping**: Powerful traits to filter all data by specific year/term/active period.
- **Admin Management Suite**: Full CRUD control over Users, Classes, Subjects, and Timetables.

### Frontend (Flutter)
- **Interactive Timetable**: Smooth vertical timeline with current class highlighting 📍.
- **Academic History**: Easy access to grades and attendance data.
- **Smart Alerts**: Dashboard notifications for upcoming exams and classes.
- **Child Switcher**: Quick context switching for parent accounts.
- **Teacher Entry System**: Specialized interfaces for bulk mark and attendance submission 📝.

---

## 💬 Communication & Notifications
### Backend (Laravel)
- **Threaded Messaging**: Full conversation support with recipient search and caching.
- **Announcements**: Role-specific broadcasts (e.g., specific to a class or school-wide).
- **Push Notifications**: Integrated with Firebase Cloud Messaging (FCM).
- **Contact Discovery**: Role-based directory (e.g., Students see Teachers, Teachers see Students).

### Frontend (Flutter)
- **Chat Interface**: Threaded messaging UI with real-time (cached) thread updates 💬.
- **Notification Center**: System alerts for attendance, grades, and exams.
- **Announcement Feed**: Clean, card-based display with multi-language support (FR/AR).
- **Contact Directory**: Easy search and selection of teachers/students for messaging.

---

## 🤖 AI Integration (Artelligence)
- **Gemini Powered**: Direct integration with Google's AI SDK.
- **Educational Filter**: Client-side logic ensuring AI responses stay helpful and school-appropriate.
- **Advanced UI**: Full Markdown support for code snippets, lists, and tables.
- **Rich Interaction**: Floating "Gemini" action button on the home screen.

---

## 🎨 System Design & UX
- **Dynamic Theming**: Support for vibrant Light Mode and sleek Dark Mode.
- **State Management**: Robust implementation using Riverpod for real-time UI updates.
- **Caching**: Local persistence of user data and preferences for offline readability.
- **Premium Aesthetics**: Glassmorphism, micro-animations, and custom iconography.
- **User Preferences**: Persistent settings for notification types (Push/Email) and quiet hours.
