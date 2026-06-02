-- Social Commerce Feed v1
-- Run this in the Supabase SQL editor after creating the project.

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  seller_id uuid not null,
  title text not null,
  description text,
  category text,
  price integer not null check (price >= 0),
  location text not null,
  seller_name text not null,
  seller_verified boolean not null default false,
  seller_trust_score numeric not null default 0 check (seller_trust_score >= 0 and seller_trust_score <= 100),
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.feed_posts (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.products(id) on delete restrict,
  seller_id uuid not null,
  media_url text not null,
  media_type text not null check (media_type in ('video', 'image')),
  caption text not null default '',
  price_snapshot integer not null check (price_snapshot >= 0),
  product_title_snapshot text not null,
  product_location_snapshot text not null,
  product_category_snapshot text,
  seller_name_snapshot text not null,
  seller_verified_snapshot boolean not null default false,
  seller_trust_score_snapshot numeric not null default 0,
  likes_count integer not null default 0 check (likes_count >= 0),
  saves_count integer not null default 0 check (saves_count >= 0),
  ranking_score numeric not null default 0,
  is_flagged boolean not null default false,
  post_day date not null default current_date,
  created_at timestamptz not null default now(),
  constraint feed_posts_verified_seller_check check (seller_verified_snapshot = true)
);

create table if not exists public.feed_post_reports (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references public.feed_posts(id) on delete cascade,
  reporter_id uuid default auth.uid(),
  reason text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.feed_post_likes (
  post_id uuid not null references public.feed_posts(id) on delete cascade,
  user_id uuid not null default auth.uid(),
  created_at timestamptz not null default now(),
  primary key (post_id, user_id)
);

create table if not exists public.feed_post_saves (
  post_id uuid not null references public.feed_posts(id) on delete cascade,
  user_id uuid not null default auth.uid(),
  created_at timestamptz not null default now(),
  primary key (post_id, user_id)
);

create unique index if not exists feed_posts_no_daily_product_spam
on public.feed_posts (seller_id, product_id, post_day);

create index if not exists feed_posts_rank_idx
on public.feed_posts (
  seller_verified_snapshot desc,
  ranking_score desc,
  created_at desc
)
where is_flagged = false;

alter table public.products enable row level security;
alter table public.feed_posts enable row level security;
alter table public.feed_post_reports enable row level security;
alter table public.feed_post_likes enable row level security;
alter table public.feed_post_saves enable row level security;

create policy "Anyone can read active products"
on public.products for select
using (is_active = true);

create policy "Anyone can read safe verified feed posts"
on public.feed_posts for select
using (is_flagged = false and seller_verified_snapshot = true);

create policy "Verified sellers can create product-linked posts"
on public.feed_posts for insert
with check (
  auth.uid() = seller_id
  and product_id is not null
  and seller_verified_snapshot = true
  and exists (
    select 1
    from public.products p
    where p.id = product_id
      and p.seller_id = seller_id
      and p.seller_verified = true
      and p.is_active = true
  )
);

create policy "Signed in users can report posts"
on public.feed_post_reports for insert
with check (auth.uid() is not null);

create policy "Users can like posts"
on public.feed_post_likes for all
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

create policy "Users can save posts"
on public.feed_post_saves for all
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

create or replace function public.toggle_feed_post_like(post_id uuid)
returns void
language plpgsql
security definer
as $$
begin
  if exists (
    select 1 from public.feed_post_likes
    where feed_post_likes.post_id = toggle_feed_post_like.post_id
      and user_id = auth.uid()
  ) then
    delete from public.feed_post_likes
    where feed_post_likes.post_id = toggle_feed_post_like.post_id
      and user_id = auth.uid();

    update public.feed_posts
    set likes_count = greatest(likes_count - 1, 0)
    where id = toggle_feed_post_like.post_id;
  else
    insert into public.feed_post_likes (post_id, user_id)
    values (toggle_feed_post_like.post_id, auth.uid());

    update public.feed_posts
    set likes_count = likes_count + 1
    where id = toggle_feed_post_like.post_id;
  end if;
end;
$$;

create or replace function public.toggle_feed_post_save(post_id uuid)
returns void
language plpgsql
security definer
as $$
begin
  if exists (
    select 1 from public.feed_post_saves
    where feed_post_saves.post_id = toggle_feed_post_save.post_id
      and user_id = auth.uid()
  ) then
    delete from public.feed_post_saves
    where feed_post_saves.post_id = toggle_feed_post_save.post_id
      and user_id = auth.uid();

    update public.feed_posts
    set saves_count = greatest(saves_count - 1, 0)
    where id = toggle_feed_post_save.post_id;
  else
    insert into public.feed_post_saves (post_id, user_id)
    values (toggle_feed_post_save.post_id, auth.uid());

    update public.feed_posts
    set saves_count = saves_count + 1
    where id = toggle_feed_post_save.post_id;
  end if;
end;
$$;

insert into storage.buckets (id, name, public)
values ('feed-media', 'feed-media', true)
on conflict (id) do nothing;

create policy "Verified sellers can upload feed media"
on storage.objects for insert
with check (
  bucket_id = 'feed-media'
  and auth.uid()::text = (storage.foldername(name))[1]
);

create policy "Public can read feed media"
on storage.objects for select
using (bucket_id = 'feed-media');
