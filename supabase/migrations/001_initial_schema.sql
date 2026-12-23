-- supabase/migrations/001_initial_schema.sql
-- Sairam LinkUp — Scalable Department-wise & Year-wise Supabase Schema
-- Supports all departments, 4 academic years per department, permanent department lock,
-- pre-registered student roster (no independent student signup), staff self-registration,
-- document storage privacy controls, and strict Student <-> Staff messaging.

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ── 1. Departments ───────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.departments (
  id TEXT PRIMARY KEY, -- e.g. 'cce', 'cse', 'ece', 'me', 'ce', 'it', 'eee'
  name TEXT NOT NULL UNIQUE,
  short_name TEXT NOT NULL UNIQUE,
  description TEXT,
  established TEXT,
  hod_name TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ── 2. Academic Years (1..4 for every department) ────────────────────────────
CREATE TABLE IF NOT EXISTS public.academic_years (
  year_number SMALLINT PRIMARY KEY CHECK (year_number BETWEEN 1 AND 4),
  label TEXT NOT NULL UNIQUE -- First Year, Second Year, Third Year, Fourth Year
);

-- ── 3. Batches ───────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.batches (
  id TEXT PRIMARY KEY, -- e.g. '2023-2027'
  start_year SMALLINT NOT NULL,
  end_year SMALLINT NOT NULL,
  CHECK (end_year > start_year)
);

-- ── 4. Authorized Students Roster (Pre-registered Allowlist) ─────────────────
-- No plaintext passwords are ever stored here.
-- Accounts are provisioned into auth.users by scripts/import_students.js
-- using the Supabase Service Role Key on a trusted backend/admin environment.
CREATE TABLE IF NOT EXISTS public.authorized_students (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  s_no INT,
  student_id TEXT NOT NULL UNIQUE,             -- e.g. 'SIT23CO005'
  registration_number TEXT NOT NULL UNIQUE,    -- e.g. '412413422059'
  full_name TEXT NOT NULL,
  institutional_email TEXT UNIQUE,             -- official email (required before provisioning)
  department_id TEXT NOT NULL REFERENCES public.departments(id),
  academic_year SMALLINT NOT NULL REFERENCES public.academic_years(year_number),
  batch_id TEXT REFERENCES public.batches(id),
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  is_provisioned BOOLEAN NOT NULL DEFAULT FALSE,
  auth_user_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_authorized_students_dept_year
  ON public.authorized_students(department_id, academic_year);

-- ── 5. User Profiles (Linked 1:1 with Supabase auth.users) ───────────────────
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT NOT NULL UNIQUE,
  full_name TEXT NOT NULL,
  role TEXT NOT NULL CHECK (role IN ('student', 'staff', 'management')),
  department_id TEXT NOT NULL REFERENCES public.departments(id),
  department_locked BOOLEAN NOT NULL DEFAULT TRUE,
  academic_year SMALLINT REFERENCES public.academic_years(year_number),
  batch_id TEXT REFERENCES public.batches(id),
  student_id TEXT UNIQUE,
  registration_number TEXT UNIQUE,
  designation TEXT,
  cgpa TEXT,
  bio TEXT,
  avatar_url TEXT,
  skills TEXT[] NOT NULL DEFAULT '{}',
  extracurriculars TEXT[] NOT NULL DEFAULT '{}',
  areas_of_expertise TEXT[] NOT NULL DEFAULT '{}',
  qualifications TEXT[] NOT NULL DEFAULT '{}',
  additional_info TEXT,
  must_change_password BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT student_requires_year CHECK (
    role <> 'student' OR academic_year IS NOT NULL
  )
);

CREATE INDEX IF NOT EXISTS idx_profiles_dept_role_year
  ON public.profiles(department_id, role, academic_year);

-- ── 6. Projects & Internships ────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.project_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  role_or_type TEXT NOT NULL DEFAULT 'Project',
  duration TEXT,
  description TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ── 7. Achievements, Certifications & Documents ──────────────────────────────
CREATE TABLE IF NOT EXISTS public.profile_records (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  category TEXT NOT NULL CHECK (category IN ('achievement', 'certification', 'document')),
  issuer TEXT,
  date_label TEXT,
  description TEXT,
  file_name TEXT,
  storage_path TEXT,
  mime_type TEXT CHECK (
    mime_type IS NULL OR mime_type IN (
      'application/pdf', 'image/png', 'image/jpeg', 'image/jpg', 'image/webp'
    )
  ),
  size_bytes INT CHECK (size_bytes IS NULL OR (size_bytes >= 0 AND size_bytes <= 5242880)),
  is_public BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ── 8. Messages (Strict Student <-> Staff Communication Only) ────────────────
CREATE TABLE IF NOT EXISTS public.messages (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  sender_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  recipient_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  body TEXT NOT NULL CHECK (length(trim(body)) > 0),
  sent_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (sender_id <> recipient_id)
);

CREATE INDEX IF NOT EXISTS idx_messages_pair
  ON public.messages(sender_id, recipient_id, sent_at);

-- ── Triggers for Database-Level Rule Enforcement ─────────────────────────────

-- Enforce permanent department after signup
CREATE OR REPLACE FUNCTION public.enforce_department_immutable()
RETURNS TRIGGER AS $$
BEGIN
  IF OLD.department_id IS DISTINCT FROM NEW.department_id THEN
    RAISE EXCEPTION 'Department is permanent after registration and cannot be changed.'
      USING ERRCODE = '42501';
  END IF;
  NEW.department_locked := TRUE;
  NEW.updated_at := NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_profiles_department_immutable ON public.profiles;
CREATE TRIGGER trg_profiles_department_immutable
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION public.enforce_department_immutable();

-- Enforce Student <-> Staff messaging only (blocks Student <-> Student at DB level)
CREATE OR REPLACE FUNCTION public.enforce_student_staff_messaging()
RETURNS TRIGGER AS $$
DECLARE
  sender_role TEXT;
  recipient_role TEXT;
BEGIN
  SELECT role INTO sender_role FROM public.profiles WHERE id = NEW.sender_id;
  SELECT role INTO recipient_role FROM public.profiles WHERE id = NEW.recipient_id;

  IF sender_role IS NULL OR recipient_role IS NULL THEN
    RAISE EXCEPTION 'Sender and recipient profiles must exist.';
  END IF;

  IF NOT (
    (sender_role = 'student' AND recipient_role = 'staff') OR
    (sender_role = 'staff' AND recipient_role = 'student')
  ) THEN
    RAISE EXCEPTION 'Direct messaging is restricted to Student <-> Staff conversations only.'
      USING ERRCODE = '42501';
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_messages_role_check ON public.messages;
CREATE TRIGGER trg_messages_role_check
  BEFORE INSERT ON public.messages
  FOR EACH ROW EXECUTE FUNCTION public.enforce_student_staff_messaging();

-- ── Row Level Security (RLS) ─────────────────────────────────────────────────
ALTER TABLE public.departments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.academic_years ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.batches ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.authorized_students ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.project_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profile_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;

-- Reference tables readable by authenticated users
CREATE POLICY "departments_read_authenticated"
  ON public.departments FOR SELECT TO authenticated USING (TRUE);

CREATE POLICY "academic_years_read_authenticated"
  ON public.academic_years FOR SELECT TO authenticated USING (TRUE);

CREATE POLICY "batches_read_authenticated"
  ON public.batches FOR SELECT TO authenticated USING (TRUE);

-- Authorized students allowlist: locked down to service role (admin) and matching student
CREATE POLICY "authorized_students_self_read"
  ON public.authorized_students FOR SELECT TO authenticated
  USING (auth.uid() = auth_user_id);

-- Profiles: Students and Staff can view profiles; users can only update their own
CREATE POLICY "profiles_select_authenticated"
  ON public.profiles FOR SELECT TO authenticated
  USING (TRUE);

CREATE POLICY "profiles_update_own"
  ON public.profiles FOR UPDATE TO authenticated
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

-- Only staff/management can self-insert a profile (students must be pre-provisioned by admin)
CREATE POLICY "profiles_insert_staff_only"
  ON public.profiles FOR INSERT TO authenticated
  WITH CHECK (
    auth.uid() = id AND role IN ('staff', 'management')
  );

-- Projects: readable by authenticated users, writable only by owner
CREATE POLICY "projects_select_authenticated"
  ON public.project_items FOR SELECT TO authenticated USING (TRUE);

CREATE POLICY "projects_manage_own"
  ON public.project_items FOR ALL TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- Profile records (achievements, certifications, docs): privacy enforced
CREATE POLICY "records_select_public_or_own"
  ON public.profile_records FOR SELECT TO authenticated
  USING (is_public = TRUE OR auth.uid() = user_id);

CREATE POLICY "records_manage_own"
  ON public.profile_records FOR ALL TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- Messages: only participants can read, Student <-> Staff trigger enforces insert
CREATE POLICY "messages_select_participants"
  ON public.messages FOR SELECT TO authenticated
  USING (auth.uid() = sender_id OR auth.uid() = recipient_id);

CREATE POLICY "messages_insert_sender"
  ON public.messages FOR INSERT TO authenticated
  WITH CHECK (auth.uid() = sender_id);

-- ── Storage Bucket for Certificates & Documents ──────────────────────────────
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'profile-documents',
  'profile-documents',
  FALSE,
  5242880,
  ARRAY['application/pdf', 'image/png', 'image/jpeg', 'image/webp']
)
ON CONFLICT (id) DO NOTHING;

CREATE POLICY "docs_upload_own_folder"
  ON storage.objects FOR INSERT TO authenticated
  WITH CHECK (
    bucket_id = 'profile-documents' AND
    (storage.foldername(name))[1] = auth.uid()::TEXT
  );

CREATE POLICY "docs_delete_own_folder"
  ON storage.objects FOR DELETE TO authenticated
  USING (
    bucket_id = 'profile-documents' AND
    (storage.foldername(name))[1] = auth.uid()::TEXT
  );

CREATE POLICY "docs_read_authenticated"
  ON storage.objects FOR SELECT TO authenticated
  USING (
    bucket_id = 'profile-documents' AND (
      (storage.foldername(name))[1] = auth.uid()::TEXT OR
      EXISTS (
        SELECT 1 FROM public.profile_records r
        WHERE r.storage_path = name AND r.is_public = TRUE
      )
    )
  );

-- ── Reference Seed Data ──────────────────────────────────────────────────────
INSERT INTO public.departments (id, name, short_name, established, hod_name) VALUES
  ('cce', 'Computer and Communication Engineering', 'CCE', '2020', 'Dr. Pachhaiammal Priya'),
  ('cse', 'Computer Science & Engineering', 'CSE', '1994', 'HOD - CSE'),
  ('ece', 'Electronics & Communication Engineering', 'ECE', '1994', 'HOD - ECE'),
  ('it',  'Information Technology', 'IT', '1997', 'HOD - IT'),
  ('me',  'Mechanical Engineering', 'ME', '1994', 'HOD - ME'),
  ('ce',  'Civil Engineering', 'CE', '1994', 'HOD - CE'),
  ('eee', 'Electrical Engineering', 'EEE', '1994', 'HOD - EEE')
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.academic_years (year_number, label) VALUES
  (1, 'First Year'),
  (2, 'Second Year'),
  (3, 'Third Year'),
  (4, 'Fourth Year')
ON CONFLICT (year_number) DO NOTHING;

INSERT INTO public.batches (id, start_year, end_year) VALUES
  ('2023-2027', 2023, 2027)
ON CONFLICT (id) DO NOTHING;
