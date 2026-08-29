-- ============================================================
-- شغّلي هذا الملف مرة واحدة فقط داخل Supabase → SQL Editor
-- ============================================================

create extension if not exists pgcrypto;

create table if not exists messages (
  id uuid primary key default gen_random_uuid(),
  content text not null check (char_length(content) between 1 and 1000),
  created_at timestamptz not null default now(),
  is_read boolean not null default false,
  is_saved boolean not null default false,
  is_archived boolean not null default false
);

-- تفعيل الحماية على مستوى الصفوف
alter table messages enable row level security;

-- أي زائر (بدون تسجيل دخول) يمكنه فقط "إضافة" رسالة، ولا يمكنه قراءة أي شيء
create policy "anyone can send a message"
on messages for insert
to anon
with check (true);

-- فقط الحساب المسجّل دخوله (أنتِ) يمكنه قراءة الرسائل
create policy "only logged-in owner can read"
on messages for select
to authenticated
using (true);

-- فقط الحساب المسجّل دخوله يمكنه تعديل الحالة (مقروءة / محفوظة / مؤرشفة)
create policy "only logged-in owner can update"
on messages for update
to authenticated
using (true);

-- فقط الحساب المسجّل دخوله يمكنه الحذف
create policy "only logged-in owner can delete"
on messages for delete
to authenticated
using (true);

-- تفعيل التحديث اللحظي (realtime) حتى تظهر الرسائل الجديدة فورًا في الصندوق
alter publication supabase_realtime add table messages;
