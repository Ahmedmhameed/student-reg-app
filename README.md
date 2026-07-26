# Student Registration System

A lightweight, real-time student registration system built with vanilla HTML/JS and Supabase.

## Features

- Role-based authentication (Admin / Volunteer)
- Real-time student registration
- Duplicate university number detection
- Admin dashboard with statistics & charts
- Volunteer management (create, activate/deactivate)
- Excel export of registrations
- Mobile responsive

## Setup

### 1. Supabase Setup

1. Create a new project at [supabase.com](https://supabase.com)
2. Open the SQL Editor and run the SQL from `database-setup.sql`
3. Go to **Authentication → Providers → Email** and turn OFF **"Confirm email"** so volunteers can log in immediately after creation
4. Create your first admin user:
   - Go to Authentication → Users → Add User
   - Create with your email and password, copy the UUID
   - Go to Table Editor → profiles → Insert row:
     - `id`: paste UUID
     - `name`: `Administrator`
     - `username`: `admin`
     - `email`: your email
     - `role`: `admin`
     - `active`: `true`

### 2. Configure App

Edit `js/supabase-config.js` and replace with your Supabase credentials:
```javascript
const SUPABASE_URL = 'https://your-project-id.supabase.co';
const SUPABASE_ANON_KEY = 'your-anon-key';
```

### 3. Test Locally

Open `index.html` in a browser. For local testing, you can use any static server (e.g., `npx serve .` or Python's `http.server`).

### 4. Deploy

- Zip the project folder
- Upload to [Netlify](https://netlify.com) via drag & drop
- Share the URL with volunteers

## File Structure

```
student-reg-app/
├── index.html          # Login page (email + password via username lookup)
├── volunteer.html      # Volunteer: register & edit students
├── admin.html          # Admin: dashboard, charts, volunteer management
├── database-setup.sql  # Supabase SQL (tables, RLS, triggers)
├── js/
│   └── supabase-config.js  # Supabase client + auth helpers
├── css/
│   └── style.css       # Custom styles
└── README.md
```

## Security Notes

- The app uses deterministic emails (`username@studentreg.local`) for Supabase Auth when creating volunteers
- RLS policies enforce data isolation at the database level
- Volunteers can only view/edit their own students; admins have full access
