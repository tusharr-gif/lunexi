-- Create a table for public profiles (accessible by everyone? No, just the user)
create table public.profiles (
  id uuid not null references auth.users(id) on delete cascade,
  email text,
  full_name text,
  avatar_url text,
  theme_mode text default 'dark',
  accent_color text default '#6366f1',
  smooth_transitions boolean default true,
  high_contrast boolean default false,
  updated_at timestamp with time zone default timezone('utc'::text, now()),
  
  primary key (id),
  constraint username_length check (char_length(full_name) >= 3)
);

-- Turn on RLS
alter table public.profiles enable row level security;

-- Create policies
create policy "Users can view their own profile." 
  on public.profiles for select 
  using ( auth.uid() = id );

create policy "Users can insert their own profile." 
  on public.profiles for insert 
  with check ( auth.uid() = id );

create policy "Users can update their own profile." 
  on public.profiles for update 
  using ( auth.uid() = id );

-- Function to handle new user signup automatically
create or replace function public.handle_new_user() 
returns trigger as $$
begin
  insert into public.profiles (id, email, full_name)
  values (new.id, new.email, new.raw_user_meta_data->>'full_name');
  return new;
end;
$$ language plpgsql security definer;

-- Trigger the function on signup
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();
