-- Skema database PostgreSQL untuk Supabase
create extension if not exists pgcrypto;

create table if not exists public.books (
 id uuid primary key default gen_random_uuid(),
 code text not null unique,
 title text not null,
 category text not null default 'Umum',
 author text,
 publisher text,
 year integer,
 stock integer not null default 0 check(stock >= 0),
 cover_url text,
 created_at timestamptz not null default now()
);
create table if not exists public.members (
 id uuid primary key default gen_random_uuid(),
 member_code text not null unique,
 name text not null,
 member_type text not null default 'Siswa' check(member_type in ('Siswa','Guru')),
 class_name text,
 phone text,
 email text,
 created_at timestamptz not null default now()
);
create table if not exists public.loans (
 id uuid primary key default gen_random_uuid(),
 member_id uuid not null references public.members(id) on delete restrict,
 book_id uuid not null references public.books(id) on delete restrict,
 loan_date date not null default current_date,
 due_date date not null,
 return_date date,
 status text not null default 'Dipinjam' check(status in ('Dipinjam','Dikembalikan')),
 created_at timestamptz not null default now(),
 check(due_date >= loan_date)
);
create index if not exists loans_member_idx on public.loans(member_id);
create index if not exists loans_book_idx on public.loans(book_id);
create index if not exists loans_status_due_idx on public.loans(status,due_date);
create table if not exists public.school_settings (
 id integer primary key default 1 check(id=1),
 school_name text not null default 'Perpustakaan Sekolah',
 officer_name text not null default 'Petugas Perpustakaan',
 loan_days integer not null default 7,
 max_books integer not null default 2,
 logo_url text
);
insert into public.school_settings(id) values(1) on conflict(id) do nothing;

-- Transaksi atomik: stok dikunci dan dikurangi hanya jika masih tersedia.
create or replace function public.borrow_book(p_member_id uuid,p_book_id uuid,p_due_date date)
returns uuid language plpgsql security definer set search_path=public as $$
declare v_loan_id uuid; v_stock integer; v_max integer; v_active integer;
begin
 select stock into v_stock from books where id=p_book_id for update;
 if not found then raise exception 'Buku tidak ditemukan'; end if;
 if v_stock < 1 then raise exception 'Stok buku habis'; end if;
 if not exists(select 1 from members where id=p_member_id) then raise exception 'Anggota tidak ditemukan'; end if;
 select max_books into v_max from school_settings where id=1;
 select count(*) into v_active from loans where member_id=p_member_id and status='Dipinjam';
 if v_active >= coalesce(v_max,2) then raise exception 'Anggota telah mencapai batas peminjaman'; end if;
 if p_due_date < current_date then raise exception 'Tanggal pengembalian tidak valid'; end if;
 update books set stock=stock-1 where id=p_book_id;
 insert into loans(member_id,book_id,due_date) values(p_member_id,p_book_id,p_due_date) returning id into v_loan_id;
 return v_loan_id;
end $$;

create or replace function public.return_book(p_loan_id uuid)
returns void language plpgsql security definer set search_path=public as $$
declare v_book_id uuid;
begin
 select book_id into v_book_id from loans where id=p_loan_id and status='Dipinjam' for update;
 if not found then raise exception 'Transaksi tidak aktif atau sudah dikembalikan'; end if;
 update loans set status='Dikembalikan',return_date=current_date where id=p_loan_id;
 update books set stock=stock+1 where id=v_book_id;
end $$;

-- Untuk instalasi awal/demo: aktifkan RLS dan kebijakan akses.
-- Untuk produksi sekolah, tambahkan Supabase Auth dan batasi kebijakan berdasarkan role.
alter table public.books enable row level security;
alter table public.members enable row level security;
alter table public.loans enable row level security;
alter table public.school_settings enable row level security;
create policy "authenticated manage books" on public.books for all to authenticated using(true) with check(true);
create policy "authenticated manage members" on public.members for all to authenticated using(true) with check(true);
create policy "authenticated manage loans" on public.loans for all to authenticated using(true) with check(true);
create policy "authenticated manage settings" on public.school_settings for all to authenticated using(true) with check(true);
grant execute on function public.borrow_book(uuid,uuid,date) to authenticated;
grant execute on function public.return_book(uuid) to authenticated;
