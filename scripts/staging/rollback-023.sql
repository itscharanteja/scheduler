-- Rollback for 023_close_anon_access: puts the 60 policies back on their original
-- roles (anon / public). This REOPENS anonymous access. Use only to recover from an outage,
-- and re-apply 023 as soon as the cause is fixed.

begin;

alter policy "Allow all on chat_channels" on public.chat_channels to public;
alter policy "Allow all on chat_messages" on public.chat_messages to public;
alter policy "anon delete custom_form_fields" on public.custom_form_fields to public;
alter policy "anon insert custom_form_fields" on public.custom_form_fields to public;
alter policy "anon read custom_form_fields" on public.custom_form_fields to public;
alter policy "anon update custom_form_fields" on public.custom_form_fields to public;
alter policy "anon insert custom_form_responses" on public.custom_form_responses to public;
alter policy "anon read custom_form_responses" on public.custom_form_responses to public;
alter policy "anon insert custom_form_submissions" on public.custom_form_submissions to public;
alter policy "anon read custom_form_submissions" on public.custom_form_submissions to public;
alter policy "anon delete custom_forms" on public.custom_forms to public;
alter policy "anon insert custom_forms" on public.custom_forms to public;
alter policy "anon read custom_forms" on public.custom_forms to public;
alter policy "anon update custom_forms" on public.custom_forms to public;
alter policy "anon_all_daily_sales" on public.daily_sales to anon;
alter policy "anon_all_dashboard_alerts" on public.dashboard_alerts to anon;
alter policy "anon_all_employee_activity" on public.employee_activity to anon;
alter policy "Allow anon delete employees" on public.employees to anon;
alter policy "Allow anon insert employees" on public.employees to anon;
alter policy "Allow anon read employees" on public.employees to anon;
alter policy "Allow anon update employees" on public.employees to anon;
alter policy "anon can insert feed_comments" on public.feed_comments to public;
alter policy "anon can read feed_comments" on public.feed_comments to public;
alter policy "anon can update feed_comments" on public.feed_comments to public;
alter policy "anon can delete feed_likes" on public.feed_likes to public;
alter policy "anon can insert feed_likes" on public.feed_likes to public;
alter policy "anon can read feed_likes" on public.feed_likes to public;
alter policy "anon can insert feed_posts" on public.feed_posts to public;
alter policy "anon can read feed_posts" on public.feed_posts to public;
alter policy "anon can update feed_posts" on public.feed_posts to public;
alter policy "anon can insert feed_reports" on public.feed_reports to public;
alter policy "anon can read feed_reports" on public.feed_reports to public;
alter policy "anon can update feed_reports" on public.feed_reports to public;
alter policy "Allow all on inventory" on public.inventory to public;
alter policy "Allow anon delete locations" on public.locations to anon;
alter policy "Allow anon insert locations" on public.locations to anon;
alter policy "Allow anon read locations" on public.locations to anon;
alter policy "Allow anon update locations" on public.locations to anon;
alter policy "Allow all on sales" on public.sales to public;
alter policy "anon insert checklist_submissions" on public.shift_checklist_submissions to public;
alter policy "anon read checklist_submissions" on public.shift_checklist_submissions to public;
alter policy "anon update checklist_submissions" on public.shift_checklist_submissions to public;
alter policy "anon delete checklist_templates" on public.shift_checklist_templates to public;
alter policy "anon insert checklist_templates" on public.shift_checklist_templates to public;
alter policy "anon read checklist_templates" on public.shift_checklist_templates to public;
alter policy "anon update checklist_templates" on public.shift_checklist_templates to public;
alter policy "Allow all on shift_logs" on public.shift_logs to public;
alter policy "anon can insert shift_logs" on public.shift_logs to public;
alter policy "anon can read shift_logs" on public.shift_logs to public;
alter policy "anon can update shift_logs" on public.shift_logs to public;
alter policy "Allow anon delete shifts" on public.shifts to anon;
alter policy "Allow anon insert shifts" on public.shifts to anon;
alter policy "Allow anon read shifts" on public.shifts to anon;
alter policy "Allow anon update shifts" on public.shifts to anon;
alter policy "anon can delete tasks" on public.tasks to public;
alter policy "anon can insert tasks" on public.tasks to public;
alter policy "anon can read tasks" on public.tasks to public;
alter policy "anon can update tasks" on public.tasks to public;
alter policy "Allow all on weather_cache" on public.weather_cache to public;
alter policy "anon_all_weather_cache" on public.weather_cache to anon;

commit;
