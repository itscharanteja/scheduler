-- Promote a staging auth user to super_admin and link them to the seeded employee.
-- 1) Create the user first: Supabase dashboard → Authentication → Users → Add user
--    (tick "Auto Confirm User").
-- 2) Run:  psql "$STAGING_DB_URL" -v admin_email='you+staging@example.com' -f scripts/staging/make-admin.sql

update public.user_profiles
   set role = 'super_admin',
       employee_id = '44444444-4444-4444-8444-444444444401'
 where id = (select id from auth.users where email = :'admin_email');

select id, role, employee_id from public.user_profiles
 where id = (select id from auth.users where email = :'admin_email');
