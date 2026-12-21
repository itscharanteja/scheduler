-- Migration: 023_close_anon_access
-- STOPGAP for audit finding C1 (employee data readable/writable without a login).
--
-- The live database has 60 policies granted to the `anon` / `public` roles, so anyone
-- holding the publishable (anon) key could read AND modify employees, shifts, chat,
-- tasks, sales and more. This moves every one of them to the `authenticated` role.
-- Policy conditions are untouched (ALTER POLICY ... TO only changes who it applies to).
--
-- What this does NOT do: it does not separate one tenant from another. Any signed-in
-- user can still reach all rows. That is the later tenant-scoped RLS work.
--
-- Requires the matching code change in lib/supabase/client.ts, which makes server-side
-- API routes use the service role. Without it, every server route that reads through
-- the data layer would be locked out. Deploy the code FIRST, then run this.
--
-- Rollback: scripts/staging/rollback-023.sql (restores the original roles).
-- Tables affected: chat_channels, chat_messages, custom_form_fields, custom_form_responses, custom_form_submissions, custom_forms, daily_sales, dashboard_alerts, employee_activity, employees, feed_comments, feed_likes, feed_posts, feed_reports, inventory, locations, sales, shift_checklist_submissions, shift_checklist_templates, shift_logs, shifts, tasks, weather_cache

begin;

alter policy "Allow all on chat_channels" on public.chat_channels to authenticated;
alter policy "Allow all on chat_messages" on public.chat_messages to authenticated;
alter policy "anon delete custom_form_fields" on public.custom_form_fields to authenticated;
alter policy "anon insert custom_form_fields" on public.custom_form_fields to authenticated;
alter policy "anon read custom_form_fields" on public.custom_form_fields to authenticated;
alter policy "anon update custom_form_fields" on public.custom_form_fields to authenticated;
alter policy "anon insert custom_form_responses" on public.custom_form_responses to authenticated;
alter policy "anon read custom_form_responses" on public.custom_form_responses to authenticated;
alter policy "anon insert custom_form_submissions" on public.custom_form_submissions to authenticated;
alter policy "anon read custom_form_submissions" on public.custom_form_submissions to authenticated;
alter policy "anon delete custom_forms" on public.custom_forms to authenticated;
alter policy "anon insert custom_forms" on public.custom_forms to authenticated;
alter policy "anon read custom_forms" on public.custom_forms to authenticated;
alter policy "anon update custom_forms" on public.custom_forms to authenticated;
alter policy "anon_all_daily_sales" on public.daily_sales to authenticated;
alter policy "anon_all_dashboard_alerts" on public.dashboard_alerts to authenticated;
alter policy "anon_all_employee_activity" on public.employee_activity to authenticated;
alter policy "Allow anon delete employees" on public.employees to authenticated;
alter policy "Allow anon insert employees" on public.employees to authenticated;
alter policy "Allow anon read employees" on public.employees to authenticated;
alter policy "Allow anon update employees" on public.employees to authenticated;
alter policy "anon can insert feed_comments" on public.feed_comments to authenticated;
alter policy "anon can read feed_comments" on public.feed_comments to authenticated;
alter policy "anon can update feed_comments" on public.feed_comments to authenticated;
alter policy "anon can delete feed_likes" on public.feed_likes to authenticated;
alter policy "anon can insert feed_likes" on public.feed_likes to authenticated;
alter policy "anon can read feed_likes" on public.feed_likes to authenticated;
alter policy "anon can insert feed_posts" on public.feed_posts to authenticated;
alter policy "anon can read feed_posts" on public.feed_posts to authenticated;
alter policy "anon can update feed_posts" on public.feed_posts to authenticated;
alter policy "anon can insert feed_reports" on public.feed_reports to authenticated;
alter policy "anon can read feed_reports" on public.feed_reports to authenticated;
alter policy "anon can update feed_reports" on public.feed_reports to authenticated;
alter policy "Allow all on inventory" on public.inventory to authenticated;
alter policy "Allow anon delete locations" on public.locations to authenticated;
alter policy "Allow anon insert locations" on public.locations to authenticated;
alter policy "Allow anon read locations" on public.locations to authenticated;
alter policy "Allow anon update locations" on public.locations to authenticated;
alter policy "Allow all on sales" on public.sales to authenticated;
alter policy "anon insert checklist_submissions" on public.shift_checklist_submissions to authenticated;
alter policy "anon read checklist_submissions" on public.shift_checklist_submissions to authenticated;
alter policy "anon update checklist_submissions" on public.shift_checklist_submissions to authenticated;
alter policy "anon delete checklist_templates" on public.shift_checklist_templates to authenticated;
alter policy "anon insert checklist_templates" on public.shift_checklist_templates to authenticated;
alter policy "anon read checklist_templates" on public.shift_checklist_templates to authenticated;
alter policy "anon update checklist_templates" on public.shift_checklist_templates to authenticated;
alter policy "Allow all on shift_logs" on public.shift_logs to authenticated;
alter policy "anon can insert shift_logs" on public.shift_logs to authenticated;
alter policy "anon can read shift_logs" on public.shift_logs to authenticated;
alter policy "anon can update shift_logs" on public.shift_logs to authenticated;
alter policy "Allow anon delete shifts" on public.shifts to authenticated;
alter policy "Allow anon insert shifts" on public.shifts to authenticated;
alter policy "Allow anon read shifts" on public.shifts to authenticated;
alter policy "Allow anon update shifts" on public.shifts to authenticated;
alter policy "anon can delete tasks" on public.tasks to authenticated;
alter policy "anon can insert tasks" on public.tasks to authenticated;
alter policy "anon can read tasks" on public.tasks to authenticated;
alter policy "anon can update tasks" on public.tasks to authenticated;
alter policy "Allow all on weather_cache" on public.weather_cache to authenticated;
alter policy "anon_all_weather_cache" on public.weather_cache to authenticated;

commit;
