# Supabase Setup & Student Import Guide

## 1. Create Schema & Security Policies
Open your **Supabase Dashboard → SQL Editor** and run:
1. `supabase/migrations/001_initial_schema.sql` — creates relational tables (`departments`, `academic_years`, `batches`, `authorized_students`, `profiles`, `project_items`, `profile_records`, `messages`), RLS policies, storage bucket `profile-documents`, permanent-department trigger, and Student ↔ Staff messaging trigger.
2. `supabase/seed/002_cce_final_year_roster.sql` — imports the 59 actual CCE Final-Year (Fourth Year, Batch `2023-2027`) student records (`student_id`, `registration_number`, `full_name`) into `authorized_students`.

## 2. Configure Environment Variables
Copy `.env.example` to `.env.local` (or add them in **Vercel → Settings → Environment Variables**):
- `SUPABASE_URL`
- `SUPABASE_ANON_KEY` (public — safe for client use)
- `SUPABASE_SERVICE_ROLE_KEY` (server/admin scripts ONLY — never expose in frontend)
- `INITIAL_STUDENT_PASSWORD` (temporary password for pre-registered student import)

## 3. Provision Student Auth Accounts (No Independent Student Signup)
1. Fill in the `institutional_email` column in `supabase/seed/cce_final_year_students.csv` with each student's official email ID.
2. Run the trusted admin script:
```bash
SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
SUPABASE_SERVICE_ROLE_KEY=YOUR_SERVICE_ROLE_KEY \
INITIAL_STUDENT_PASSWORD=YourCommonTempPassword \
node scripts/import_students.js supabase/seed/cce_final_year_students.csv
```
Each student account is created securely in Supabase Auth with `must_change_password = true`, forcing them to set a personal password on first login.
