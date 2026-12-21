-- Fake data for the STAGING database only. No real people.
-- Uses the same location id as lib/constants.ts so the app works unchanged.

insert into public.locations (id, name, address) values
  ('22222222-2222-4222-8222-222222222222', 'Staging Test Location', 'Test Street 1')
on conflict (id) do nothing;

insert into public.employees (id, name, role, contract_hours, max_weekly_hours, employment_type, phone, location_id, hourly_rate) values
  ('44444444-4444-4444-8444-444444444401', 'Ada Admin',   'shiftleader', 40, 48, 'full-time', '+46700000001', '22222222-2222-4222-8222-222222222222', 200),
  ('44444444-4444-4444-8444-444444444402', 'Tess Tester', 'service',     20, 40, 'part-time', '+46700000002', '22222222-2222-4222-8222-222222222222', 150),
  ('44444444-4444-4444-8444-444444444403', 'Sam Sample',  'service',     30, 40, 'part-time', '+46700000003', '22222222-2222-4222-8222-222222222222', 150),
  ('44444444-4444-4444-8444-444444444404', 'Rita Rutin',  'rutin',       35, 48, 'full-time', '+46700000004', '22222222-2222-4222-8222-222222222222', 170)
on conflict (id) do nothing;

-- Second location so cross-location behaviour can be tested.
insert into public.locations (id, name, address) values
  ('33333333-3333-4333-8333-333333333333', 'Staging Second Location', 'Test Street 2')
on conflict (id) do nothing;
