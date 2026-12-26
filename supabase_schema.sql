-- ============================================================================
-- Nitin Mahadev (nithrium) Portfolio - Complete Supabase Schema & Seed Data
-- Run this single SQL file in your Supabase SQL Editor.
-- ============================================================================

-- 1. Extensions
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- 2. Tables
CREATE TABLE IF NOT EXISTS public.profile_settings (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  full_name text NOT NULL DEFAULT 'Nitin Mahadev',
  handle text NOT NULL DEFAULT 'nithrium',
  headline text NOT NULL DEFAULT 'Ethical Hacker & Full Stack Developer',
  subheadline text NOT NULL DEFAULT 'Building AI-powered mobile apps, resilient web platforms, and security-first tools.',
  about_text text NOT NULL DEFAULT 'Computer Science & Engineering student at Vidyavardhaka College of Engineering (VVCE), Mysuru. Passionate about Ethical Hacking, Malware Analysis, Flutter cross-platform engineering, and applied AI.',
  location text NOT NULL DEFAULT 'Mysuru, India',
  email text NOT NULL DEFAULT 'nithrium.me@protonmail.com',
  website_url text NOT NULL DEFAULT 'https://nithrium.duckdns.org',
  github_url text NOT NULL DEFAULT 'https://github.com/nithrium',
  linkedin_url text NOT NULL DEFAULT 'https://www.linkedin.com/in/nitin-mahadev-545455448',
  resume_url text NOT NULL DEFAULT '',
  avatar_url text NOT NULL DEFAULT 'https://avatars.githubusercontent.com/u/250771780?v=4',
  available_for_work boolean NOT NULL DEFAULT true,
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.projects (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title text NOT NULL,
  slug text NOT NULL UNIQUE,
  tagline text NOT NULL DEFAULT '',
  description text NOT NULL,
  category text NOT NULL DEFAULT 'Flutter',
  tech_stack text[] NOT NULL DEFAULT '{}',
  github_url text NOT NULL DEFAULT '',
  live_url text NOT NULL DEFAULT '',
  image_url text NOT NULL DEFAULT '',
  highlights text[] NOT NULL DEFAULT '{}',
  is_flagship boolean NOT NULL DEFAULT false,
  is_featured boolean NOT NULL DEFAULT true,
  display_order integer NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.education (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  institution text NOT NULL,
  degree text NOT NULL,
  field_of_study text NOT NULL DEFAULT '',
  location text NOT NULL DEFAULT '',
  start_year text NOT NULL,
  end_year text NOT NULL DEFAULT 'Present',
  grade text NOT NULL DEFAULT '',
  description text NOT NULL DEFAULT '',
  highlights text[] NOT NULL DEFAULT '{}',
  display_order integer NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.skills (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  category text NOT NULL DEFAULT 'Languages',
  proficiency integer NOT NULL DEFAULT 85 CHECK (proficiency BETWEEN 1 AND 100),
  display_order integer NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS public.contact_messages (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  sender_name text NOT NULL,
  sender_email text NOT NULL,
  subject text NOT NULL DEFAULT 'Portfolio Inquiry',
  message text NOT NULL,
  is_read boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- 3. Indexes
CREATE INDEX IF NOT EXISTS idx_projects_order ON public.projects (is_flagship DESC, display_order ASC, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_projects_category ON public.projects (category);
CREATE INDEX IF NOT EXISTS idx_education_order ON public.education (display_order ASC);
CREATE INDEX IF NOT EXISTS idx_skills_order ON public.skills (category, display_order ASC);
CREATE INDEX IF NOT EXISTS idx_messages_created_at ON public.contact_messages (created_at DESC);

-- 4. Row-Level Security (RLS)
ALTER TABLE public.profile_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.projects ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.education ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.skills ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.contact_messages ENABLE ROW LEVEL SECURITY;

-- Public read access for portfolio content
CREATE POLICY "Public read profile_settings"
  ON public.profile_settings FOR SELECT
  USING (true);

CREATE POLICY "Public read projects"
  ON public.projects FOR SELECT
  USING (true);

CREATE POLICY "Public read education"
  ON public.education FOR SELECT
  USING (true);

CREATE POLICY "Public read skills"
  ON public.skills FOR SELECT
  USING (true);

-- Authenticated admin full write access
CREATE POLICY "Admin manage profile_settings"
  ON public.profile_settings FOR ALL
  USING ((select auth.role()) = 'authenticated')
  WITH CHECK ((select auth.role()) = 'authenticated');

CREATE POLICY "Admin manage projects"
  ON public.projects FOR ALL
  USING ((select auth.role()) = 'authenticated')
  WITH CHECK ((select auth.role()) = 'authenticated');

CREATE POLICY "Admin manage education"
  ON public.education FOR ALL
  USING ((select auth.role()) = 'authenticated')
  WITH CHECK ((select auth.role()) = 'authenticated');

CREATE POLICY "Admin manage skills"
  ON public.skills FOR ALL
  USING ((select auth.role()) = 'authenticated')
  WITH CHECK ((select auth.role()) = 'authenticated');

-- Contact messages: anyone can submit; only authenticated admin can read/update/delete
GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT SELECT ON public.profile_settings, public.projects, public.education, public.skills TO anon, authenticated;
GRANT INSERT, UPDATE, DELETE ON public.profile_settings, public.projects, public.education, public.skills TO authenticated;
GRANT INSERT ON public.contact_messages TO anon, authenticated;
GRANT SELECT, UPDATE, DELETE ON public.contact_messages TO authenticated;

CREATE POLICY "Public insert contact_messages"
  ON public.contact_messages FOR INSERT
  WITH CHECK (
    char_length(trim(sender_name)) > 0
    AND char_length(trim(sender_email)) > 3
    AND char_length(trim(message)) > 0
  );

CREATE POLICY "Admin read contact_messages"
  ON public.contact_messages FOR SELECT
  USING ((select auth.role()) = 'authenticated');

CREATE POLICY "Admin update contact_messages"
  ON public.contact_messages FOR UPDATE
  USING ((select auth.role()) = 'authenticated')
  WITH CHECK ((select auth.role()) = 'authenticated');

CREATE POLICY "Admin delete contact_messages"
  ON public.contact_messages FOR DELETE
  USING ((select auth.role()) = 'authenticated');

-- 5. Storage Bucket for Resumes & Project Screenshots
INSERT INTO storage.buckets (id, name, public)
VALUES ('portfolio-assets', 'portfolio-assets', true)
ON CONFLICT (id) DO NOTHING;

CREATE POLICY "Public read portfolio-assets"
  ON storage.objects FOR SELECT
  USING (bucket_id = 'portfolio-assets');

CREATE POLICY "Admin upload portfolio-assets"
  ON storage.objects FOR INSERT
  WITH CHECK (bucket_id = 'portfolio-assets' AND (select auth.role()) = 'authenticated');

CREATE POLICY "Admin update portfolio-assets"
  ON storage.objects FOR UPDATE
  USING (bucket_id = 'portfolio-assets' AND (select auth.role()) = 'authenticated');

CREATE POLICY "Admin delete portfolio-assets"
  ON storage.objects FOR DELETE
  USING (bucket_id = 'portfolio-assets' AND (select auth.role()) = 'authenticated');

-- 6. Seed Data
INSERT INTO public.profile_settings (
  full_name, handle, headline, subheadline, about_text, location, email, website_url, github_url, linkedin_url
)
SELECT
  'Nitin Mahadev',
  'nithrium',
  'Ethical Hacker & Full Stack Developer',
  'Crafting AI-powered mobile applications, intelligent agriculture & water-tech systems, and security-first full-stack software.',
  'Computer Science & Engineering student at Vidyavardhaka College of Engineering (VVCE), Mysuru. I build cross-platform Flutter apps, AI/ML solutions like WeedGuard AI and Hydro IQ, Python automation agents, and cybersecurity tools.',
  'Mysuru, India',
  'nithrium.me@protonmail.com',
  'https://nithrium.duckdns.org',
  'https://github.com/nithrium',
  'https://www.linkedin.com/in/nitin-mahadev-545455448'
WHERE NOT EXISTS (SELECT 1 FROM public.profile_settings);

INSERT INTO public.projects (
  title, slug, tagline, description, category, tech_stack, github_url, live_url, highlights, is_flagship, is_featured, display_order
) VALUES
(
  'WeedGuard AI',
  'weedguard-ai',
  'AI-Powered Precision Weed Identification & Field Management',
  'Precision agriculture mobile application using computer vision and AI to identify weed species in real time, analyze field health, and recommend targeted weed management strategies that reduce herbicide waste.',
  'AI',
  ARRAY['Flutter', 'Dart', 'Computer Vision', 'AI/ML', 'Mobile'],
  'https://github.com/nithrium/weedguard-ai',
  '',
  ARRAY['Real-time crop vs. weed classification', 'Field-level infestation analysis', 'Targeted treatment recommendations'],
  true, true, 1
),
(
  'Hydro IQ',
  'hydro-iq',
  'Smart Water Intelligence & Conservation Platform',
  'Intelligent water monitoring, analytics, and conservation platform engineered to track usage patterns, detect anomalies, and optimize water distribution with real-time dashboards and automated alerts.',
  'AI',
  ARRAY['Flutter', 'Cloud DB', 'IoT Analytics', 'Dart', 'AI'],
  'https://github.com/nithrium',
  '',
  ARRAY['Real-time water quality & usage telemetry', 'Anomaly & leak alert engine', 'Actionable conservation insights'],
  true, true, 2
),
(
  'PhishEye',
  'phisheye',
  'Phishing Detection & URL Threat Analysis',
  'Security-focused Flutter application built to inspect suspicious URLs, detect phishing indicators, and protect users from social engineering attacks.',
  'Cybersecurity',
  ARRAY['Flutter', 'Dart', 'Cybersecurity', 'Threat Intel'],
  'https://github.com/nithrium/phisheye',
  '',
  ARRAY['URL heuristic inspection', 'Phishing risk scoring', 'Clean security-first mobile UX'],
  false, true, 3
),
(
  'DevDebt Agent',
  'devdebt-agent',
  'Autonomous Technical Debt Analyzer',
  'Python-based AI agent that scans repositories to surface technical debt, code smells, and prioritized refactoring recommendations.',
  'Python',
  ARRAY['Python', 'AI Agents', 'Static Analysis'],
  'https://github.com/nithrium/devdebt-agent',
  '',
  ARRAY['Automated codebase scanning', 'Actionable debt prioritization'],
  false, true, 4
),
(
  'HostelHub',
  'hostelhub',
  'Campus Hostel Operations & Student Portal',
  'Cross-platform Flutter application streamlining hostel room allocation, maintenance requests, notices, and student communication.',
  'Flutter',
  ARRAY['Flutter', 'Dart', 'Full Stack'],
  'https://github.com/nithrium/hostelhub',
  '',
  ARRAY['Student & warden workflows', 'Issue tracking & announcements'],
  false, true, 5
),
(
  'FashionTrend AI',
  'fashiontrend-ai',
  'AI Style & Trend Discovery App',
  'Flutter application leveraging AI recommendations to surface emerging fashion trends and personalized outfit suggestions.',
  'AI',
  ARRAY['Flutter', 'Dart', 'AI'],
  'https://github.com/nithrium/fashiontrend-ai',
  '',
  ARRAY['Personalized trend feed', 'Modern responsive UI'],
  false, true, 6
),
(
  'Snake OpenEnv',
  'snake-openenv',
  'OpenEnv Hackathon RL Environment',
  'Python environment built for the OpenEnv Hackathon enabling reinforcement learning agents to train and benchmark on classic Snake.',
  'Python',
  ARRAY['Python', 'OpenEnv', 'Reinforcement Learning'],
  'https://github.com/nithrium/snake-openenv',
  '',
  ARRAY['OpenEnv hackathon submission', 'Agent-ready observation/action loop'],
  false, true, 7
),
(
  'FitZone',
  'fitzone',
  'Full-Stack Fitness & Workout Web Platform',
  'Server-rendered web application built with Node.js and EJS for workout tracking, fitness plans, and member management.',
  'Web',
  ARRAY['EJS', 'Node.js', 'JavaScript', 'Web'],
  'https://github.com/nithrium/FitZone',
  '',
  ARRAY['Dynamic EJS templates', 'Responsive web layout'],
  false, true, 8
),
(
  'VVCE Timetable',
  'vvce-timetable',
  'Smart Academic Schedule Companion',
  'Flutter utility tailored for VVCE students to view daily class schedules, lab sessions, and quick timetable lookups.',
  'Flutter',
  ARRAY['Flutter', 'Dart', 'Productivity'],
  'https://github.com/nithrium/vvce_timetable',
  '',
  ARRAY['Fast offline-friendly schedule view', 'Built for VVCE students'],
  false, true, 9
),
(
  'Nexus Graph',
  'nexus-graph',
  'Social Network Friend Suggestion & Graph Traversal Engine',
  'Interactive social network friend suggestion and graph traversal engine (BFS & DFS) built with Flutter Web, Dart data structures, and PostgreSQL.',
  'Flutter',
  ARRAY['Flutter Web', 'Dart', 'BFS / DFS', 'PostgreSQL'],
  'https://github.com/nithrium/nexus-graph',
  '',
  ARRAY['Interactive BFS & DFS traversal', 'PostgreSQL graph persistence'],
  false, true, 10
),
(
  'Smart Grain IoT',
  'smart-grain-iot',
  'Smart Grain Storage Telemetry & IoT Monitoring',
  'TypeScript-powered IoT monitoring and telemetry platform designed for smart grain storage conditions, environmental sensing, and real-time alerts.',
  'Web',
  ARRAY['TypeScript', 'IoT', 'Telemetry', 'Web'],
  'https://github.com/nithrium/Smart-Grain-IOT',
  '',
  ARRAY['Real-time sensor telemetry', 'Automated threshold alerts'],
  false, true, 11
),
(
  'Bank Transaction Management',
  'bank-transaction-management',
  'Modern Banking & Transaction Ledger System',
  'Full-stack JavaScript banking transaction management system for tracking account balances, transfers, and structured ledger histories.',
  'Web',
  ARRAY['JavaScript', 'Web', 'FinTech', 'Full Stack'],
  'https://github.com/nithrium/Bank-Transaction-Management',
  '',
  ARRAY['Structured transaction ledger', 'Account & transfer workflows'],
  false, true, 12
)
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.education (
  institution, degree, field_of_study, location, start_year, end_year, grade, description, highlights, display_order
)
SELECT
  'Vidyavardhaka College of Engineering (VVCE)',
  'Bachelor of Engineering (B.E.)',
  'Computer Science & Engineering',
  'Mysuru, Karnataka, India',
  '2025',
  '2029',
  'Pursuing',
  'Focused on systems programming, cybersecurity, full-stack web & mobile engineering, and applied artificial intelligence.',
  ARRAY['Active builder of AI & Flutter applications (WeedGuard AI, Hydro IQ, VVCE Timetable)', 'Focus areas: Cybersecurity, Malware Analysis, Linux, C/C++, Python'],
  1
WHERE NOT EXISTS (SELECT 1 FROM public.education);

INSERT INTO public.skills (name, category, proficiency, display_order)
SELECT v.name, v.category, v.proficiency, v.display_order
FROM (VALUES
  ('Dart', 'Languages', 92, 1),
  ('Python', 'Languages', 88, 2),
  ('C', 'Languages', 85, 3),
  ('C++', 'Languages', 80, 4),
  ('JavaScript', 'Languages', 82, 5),
  ('Assembly (ASM)', 'Languages', 70, 6),
  ('Flutter (Mobile & Web)', 'Frameworks & Cloud', 92, 1),
  ('Supabase & PostgreSQL', 'Frameworks & Cloud', 86, 2),
  ('Node.js / EJS', 'Frameworks & Cloud', 80, 3),
  ('Git & GitHub', 'Frameworks & Cloud', 90, 4),
  ('Ethical Hacking', 'Security & Systems', 85, 1),
  ('Malware Analysis', 'Security & Systems', 78, 2),
  ('Linux', 'Security & Systems', 88, 3),
  ('Computer Vision / AI', 'Security & Systems', 82, 4)
) AS v(name, category, proficiency, display_order)
WHERE NOT EXISTS (SELECT 1 FROM public.skills);
