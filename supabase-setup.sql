-- Aibin SNS運用管制塔 - Supabaseテーブル作成
-- このSQLをSupabaseダッシュボード > SQL Editor で実行してください

-- 共有データテーブル（全員で同じ内容を見るデータ）
create table if not exists kv_shared (
  key text primary key,
  value text not null,
  updated_at timestamptz default now()
);

-- 個人データテーブル（端末ごとに分かれるデータ：外注者セッション情報など）
create table if not exists kv_personal (
  device_id text not null,
  key text not null,
  value text not null,
  updated_at timestamptz default now(),
  primary key (device_id, key)
);

-- インデックス
create index if not exists idx_kv_personal_device on kv_personal(device_id);

-- Row Level Security（RLS）を有効化
alter table kv_shared enable row level security;
alter table kv_personal enable row level security;

-- 匿名ユーザーでも読み書き可能にする（このアプリは独自のPIN/コード認証で守る）
create policy "anyone can read shared" on kv_shared for select using (true);
create policy "anyone can write shared" on kv_shared for insert with check (true);
create policy "anyone can update shared" on kv_shared for update using (true);
create policy "anyone can delete shared" on kv_shared for delete using (true);

create policy "anyone can read personal" on kv_personal for select using (true);
create policy "anyone can write personal" on kv_personal for insert with check (true);
create policy "anyone can update personal" on kv_personal for update using (true);
create policy "anyone can delete personal" on kv_personal for delete using (true);
