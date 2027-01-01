-- Run this once in Supabase Dashboard > SQL Editor.
-- BOTUK stores its complete operational state as one JSONB document.
create table if not exists public.bot_state (
  id integer primary key check (id = 1),
  data jsonb not null,
  updated_at timestamptz not null default now()
);

-- Service-role key is used only on the Render server; never expose it in browser code.
alter table public.bot_state enable row level security;

create or replace function public.bot_state_touch_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists bot_state_updated_at on public.bot_state;
create trigger bot_state_updated_at
before update on public.bot_state
for each row execute function public.bot_state_touch_updated_at();
