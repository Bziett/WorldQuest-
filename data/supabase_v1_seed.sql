-- WordQuest Supabase v1 seed data
-- Run after supabase_v1.sql.

-- ----------
-- Seed minimal catalog data
-- ----------
insert into public.difficulty_levels (id, code, name, weight)
values
  (1, 'easy', 'Easy', 1),
  (2, 'medium', 'Medium', 2),
  (3, 'hard', 'Hard', 3)
on conflict (id) do nothing;

insert into public.categories (code, name, description, sort_order, is_active)
values
  ('general', 'General', 'General knowledge', 1, true),
  ('vocab', 'Vocabulary', 'Word and language practice', 2, true),
  ('grammar', 'Grammar', 'Grammar practice', 3, true)
on conflict (code) do nothing;

insert into public.worlds (code, name, order_index, theme_key, is_active)
values
  ('city_talk', 'City Talk', 1, 'city', true),
  ('tech_lab', 'Tech Lab', 2, 'tech', true)
on conflict (code) do nothing;

insert into public.nodes (world_id, node_type, order_index, unlock_level, title)
select id, 'battle', 1, 1, 'City Talk 1'
from public.worlds
where code = 'city_talk'
on conflict (world_id, order_index) do nothing;

insert into public.nodes (world_id, node_type, order_index, unlock_level, title)
select id, 'battle', 2, 1, 'City Talk 2'
from public.worlds
where code = 'city_talk'
on conflict (world_id, order_index) do nothing;

insert into public.nodes (world_id, node_type, order_index, unlock_level, title)
select id, 'boss', 3, 1, 'City Talk Boss'
from public.worlds
where code = 'city_talk'
on conflict (world_id, order_index) do nothing;

insert into public.nodes (world_id, node_type, order_index, unlock_level, title)
select id, 'battle', 1, 2, 'Tech Lab 1'
from public.worlds
where code = 'tech_lab'
on conflict (world_id, order_index) do nothing;

insert into public.nodes (world_id, node_type, order_index, unlock_level, title)
select id, 'boss', 2, 2, 'Tech Lab Boss'
from public.worlds
where code = 'tech_lab'
on conflict (world_id, order_index) do nothing;

-- ----------
-- Seed sample questions (battle/boss/speed)
-- ----------
insert into public.questions (
  category_id,
  difficulty_id,
  world_id,
  mode,
  clue,
  answer,
  answer_normalized,
  payload_json,
  is_active
)
select c.id, 1, w.id, 'battle',
       'Choose the correct word for xin chao',
       'hello', 'hello',
       '{"choices":["hello","goodbye","thanks","sorry"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'city_talk'
  and c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'battle'
      and q.clue = 'Choose the correct word for xin chao'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 1, w.id, 'battle',
       'Choose the correct word for tam biet',
       'goodbye', 'goodbye',
       '{"choices":["hello","goodbye","thanks","please"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'city_talk'
  and c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'battle'
      and q.clue = 'Choose the correct word for tam biet'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 1, w.id, 'battle',
       'Fill: I ___ a student.',
       'am', 'am',
       '{"choices":["am","is","are","be"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'city_talk'
  and c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'battle'
      and q.clue = 'Fill: I ___ a student.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 1, w.id, 'battle',
       'Choose the correct plural: book -> ?',
       'books', 'books',
       '{"choices":["books","bookes","bookz","book"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'city_talk'
  and c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'battle'
      and q.clue = 'Choose the correct plural: book -> ?'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 1, w.id, 'battle',
       'Choose the correct word: She ___ happy.',
       'is', 'is',
       '{"choices":["is","are","am","be"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'city_talk'
  and c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'battle'
      and q.clue = 'Choose the correct word: She ___ happy.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 2, w.id, 'boss',
       'Past tense of go',
       'went', 'went',
       '{"choices":["went","goed","go","going"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'city_talk'
  and c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'boss'
      and q.clue = 'Past tense of go'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 2, w.id, 'boss',
       'Choose: They ___ soccer yesterday.',
       'played', 'played',
       '{"choices":["played","play","plays","playing"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'city_talk'
  and c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'boss'
      and q.clue = 'Choose: They ___ soccer yesterday.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 2, w.id, 'boss',
       'Choose: We ___ at 7 pm.',
       'will meet', 'will meet',
       '{"choices":["will meet","meets","met","meeting"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'city_talk'
  and c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'boss'
      and q.clue = 'Choose: We ___ at 7 pm.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 2, w.id, 'boss',
       'Choose: He has ___ his homework.',
       'finished', 'finished',
       '{"choices":["finished","finish","finishing","finishes"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'city_talk'
  and c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'boss'
      and q.clue = 'Choose: He has ___ his homework.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 2, w.id, 'boss',
       'Choose: I have been ___ here for two years.',
       'living', 'living',
       '{"choices":["living","live","lived","lives"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'city_talk'
  and c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'boss'
      and q.clue = 'Choose: I have been ___ here for two years.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 1, w.id, 'battle',
       'Choose the correct word for man hinh',
       'screen', 'screen',
       '{"choices":["screen","keyboard","mouse","printer"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'tech_lab'
  and c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'battle'
      and q.clue = 'Choose the correct word for man hinh'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 1, w.id, 'battle',
       'Choose the correct word for ban phim',
       'keyboard', 'keyboard',
       '{"choices":["keyboard","screen","mouse","speaker"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'tech_lab'
  and c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'battle'
      and q.clue = 'Choose the correct word for ban phim'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 1, w.id, 'battle',
       'Choose the correct word for chuot',
       'mouse', 'mouse',
       '{"choices":["mouse","screen","printer","camera"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'tech_lab'
  and c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'battle'
      and q.clue = 'Choose the correct word for chuot'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 1, w.id, 'battle',
       'Choose the correct word for tai nghe',
       'headphones', 'headphones',
       '{"choices":["headphones","printer","speaker","microphone"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'tech_lab'
  and c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'battle'
      and q.clue = 'Choose the correct word for tai nghe'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 1, w.id, 'battle',
       'Choose the correct word for may in',
       'printer', 'printer',
       '{"choices":["printer","screen","mouse","tablet"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'tech_lab'
  and c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'battle'
      and q.clue = 'Choose the correct word for may in'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 2, w.id, 'boss',
       'Choose: The system needs an ___ to fix bugs.',
       'update', 'update',
       '{"choices":["update","upload","upgrade","undo"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'tech_lab'
  and c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'boss'
      and q.clue = 'Choose: The system needs an ___ to fix bugs.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 2, w.id, 'boss',
       'Choose: Save the file to the ___ drive.',
       'hard', 'hard',
       '{"choices":["hard","soft","cold","fast"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'tech_lab'
  and c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'boss'
      and q.clue = 'Choose: Save the file to the ___ drive.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 2, w.id, 'boss',
       'Choose: A ___ protects the computer from viruses.',
       'firewall', 'firewall',
       '{"choices":["firewall","folder","screen","battery"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'tech_lab'
  and c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'boss'
      and q.clue = 'Choose: A ___ protects the computer from viruses.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 2, w.id, 'boss',
       'Choose: We ___ the app yesterday.',
       'installed', 'installed',
       '{"choices":["installed","install","installs","installing"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'tech_lab'
  and c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'boss'
      and q.clue = 'Choose: We ___ the app yesterday.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 2, w.id, 'boss',
       'Choose: The database stores data in a ___.',
       'table', 'table',
       '{"choices":["table","label","cable","folder"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'tech_lab'
  and c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'boss'
      and q.clue = 'Choose: The database stores data in a ___.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 1, null, 'speed',
       'Choose the correct word for xin loi',
       'sorry', 'sorry',
       '{"choices":["sorry","hello","thanks","goodbye"]}'::jsonb,
       true
from public.categories c
where c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id is null
      and q.mode = 'speed'
      and q.clue = 'Choose the correct word for xin loi'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 1, null, 'speed',
       'Choose: He ___ a bike.',
       'has', 'has',
       '{"choices":["has","have","having","had"]}'::jsonb,
       true
from public.categories c
where c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id is null
      and q.mode = 'speed'
      and q.clue = 'Choose: He ___ a bike.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 1, null, 'speed',
       'Choose: She ___ to music now.',
       'is listening', 'is listening',
       '{"choices":["is listening","listens","listen","listened"]}'::jsonb,
       true
from public.categories c
where c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id is null
      and q.mode = 'speed'
      and q.clue = 'Choose: She ___ to music now.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 1, null, 'speed',
       'Choose: We ___ coffee every morning.',
       'drink', 'drink',
       '{"choices":["drink","drinks","drank","drinking"]}'::jsonb,
       true
from public.categories c
where c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id is null
      and q.mode = 'speed'
      and q.clue = 'Choose: We ___ coffee every morning.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 1, null, 'speed',
       'The opposite of hot is ___.',
       'cold', 'cold',
       '{"choices":["cold","warm","dry","old"]}'::jsonb,
       true
from public.categories c
where c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id is null
      and q.mode = 'speed'
      and q.clue = 'The opposite of hot is ___.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 1, null, 'speed',
       'A baby cat is a ___.',
       'kitten', 'kitten',
       '{"choices":["kitten","puppy","duckling","calf"]}'::jsonb,
       true
from public.categories c
where c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id is null
      and q.mode = 'speed'
      and q.clue = 'A baby cat is a ___.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 1, null, 'speed',
       '___ you help me?',
       'can', 'can',
       '{"choices":["can","do","does","did"]}'::jsonb,
       true
from public.categories c
where c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id is null
      and q.mode = 'speed'
      and q.clue = '___ you help me?'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 1, null, 'speed',
       'The color of the sky is ___.',
       'blue', 'blue',
       '{"choices":["blue","green","red","yellow"]}'::jsonb,
       true
from public.categories c
where c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id is null
      and q.mode = 'speed'
      and q.clue = 'The color of the sky is ___.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 1, w.id, 'battle',
       'Choose the correct word for cam on',
       'thanks', 'thanks',
       '{"choices":["thanks","please","sorry","hello"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'city_talk'
  and c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'battle'
      and q.clue = 'Choose the correct word for cam on'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 1, w.id, 'battle',
       'Choose the correct word for lam on',
       'please', 'please',
       '{"choices":["please","thanks","sorry","goodbye"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'city_talk'
  and c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'battle'
      and q.clue = 'Choose the correct word for lam on'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 1, w.id, 'battle',
       'Choose the correct word for buoi sang',
       'morning', 'morning',
       '{"choices":["morning","evening","night","afternoon"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'city_talk'
  and c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'battle'
      and q.clue = 'Choose the correct word for buoi sang'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 1, w.id, 'battle',
       'Choose the correct word for toi nay',
       'tonight', 'tonight',
       '{"choices":["tonight","today","tomorrow","yesterday"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'city_talk'
  and c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'battle'
      and q.clue = 'Choose the correct word for toi nay'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 1, w.id, 'battle',
       'Choose: She drinks water every ___.',
       'day', 'day',
       '{"choices":["day","days","daily","night"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'city_talk'
  and c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'battle'
      and q.clue = 'Choose: She drinks water every ___.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 2, w.id, 'boss',
       'Choose: He ___ to school by bus.',
       'goes', 'goes',
       '{"choices":["goes","go","went","going"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'city_talk'
  and c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'boss'
      and q.clue = 'Choose: He ___ to school by bus.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 2, w.id, 'boss',
       'Choose: They were ___ at the party.',
       'happy', 'happy',
       '{"choices":["happy","happily","happiness","happen"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'city_talk'
  and c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'boss'
      and q.clue = 'Choose: They were ___ at the party.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 2, w.id, 'boss',
       'Choose: I ___ finished.',
       'have', 'have',
       '{"choices":["have","has","had","having"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'city_talk'
  and c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'boss'
      and q.clue = 'Choose: I ___ finished.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 2, w.id, 'boss',
       'Choose: She ___ been here.',
       'has', 'has',
       '{"choices":["has","have","had","having"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'city_talk'
  and c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'boss'
      and q.clue = 'Choose: She ___ been here.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 2, w.id, 'boss',
       'Choose: We ___ English now.',
       'are learning', 'are learning',
       '{"choices":["are learning","learns","learn","learned"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'city_talk'
  and c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'boss'
      and q.clue = 'Choose: We ___ English now.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 1, w.id, 'battle',
       'Choose: There ___ many bugs.',
       'are', 'are',
       '{"choices":["are","is","was","be"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'tech_lab'
  and c.code = 'grammar'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'battle'
      and q.clue = 'Choose: There ___ many bugs.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 1, w.id, 'battle',
       'Choose: This is ___ test.',
       'a', 'a',
       '{"choices":["a","an","the","no"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'tech_lab'
  and c.code = 'grammar'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'battle'
      and q.clue = 'Choose: This is ___ test.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 1, w.id, 'battle',
       'Choose: I ___ coding.',
       'am', 'am',
       '{"choices":["am","is","are","be"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'tech_lab'
  and c.code = 'grammar'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'battle'
      and q.clue = 'Choose: I ___ coding.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 1, w.id, 'battle',
       'Choose: They ___ online.',
       'are', 'are',
       '{"choices":["are","is","am","be"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'tech_lab'
  and c.code = 'grammar'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'battle'
      and q.clue = 'Choose: They ___ online.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 1, w.id, 'battle',
       'Choose: It ___ ready.',
       'is', 'is',
       '{"choices":["is","are","am","be"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'tech_lab'
  and c.code = 'grammar'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'battle'
      and q.clue = 'Choose: It ___ ready.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 2, w.id, 'boss',
       'Choose: The file was ___.',
       'deleted', 'deleted',
       '{"choices":["deleted","delete","deleting","deletes"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'tech_lab'
  and c.code = 'grammar'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'boss'
      and q.clue = 'Choose: The file was ___.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 2, w.id, 'boss',
       'Choose: The app has ___ updated.',
       'been', 'been',
       '{"choices":["been","be","being","is"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'tech_lab'
  and c.code = 'grammar'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'boss'
      and q.clue = 'Choose: The app has ___ updated.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 2, w.id, 'boss',
       'Choose: We ___ a backup.',
       'made', 'made',
       '{"choices":["made","make","making","makes"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'tech_lab'
  and c.code = 'grammar'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'boss'
      and q.clue = 'Choose: We ___ a backup.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 2, w.id, 'boss',
       'Choose: The device is ___.',
       'connected', 'connected',
       '{"choices":["connected","connect","connecting","connects"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'tech_lab'
  and c.code = 'grammar'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'boss'
      and q.clue = 'Choose: The device is ___.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 2, w.id, 'boss',
       'Choose: The server ___ down.',
       'is', 'is',
       '{"choices":["is","are","was","be"]}'::jsonb,
       true
from public.worlds w
cross join public.categories c
where w.code = 'tech_lab'
  and c.code = 'grammar'
  and not exists (
    select 1 from public.questions q
    where q.world_id = w.id
      and q.mode = 'boss'
      and q.clue = 'Choose: The server ___ down.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 1, null, 'speed',
       'Choose: He ___ fast.',
       'runs', 'runs',
       '{"choices":["runs","run","ran","running"]}'::jsonb,
       true
from public.categories c
where c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id is null
      and q.mode = 'speed'
      and q.clue = 'Choose: He ___ fast.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 1, null, 'speed',
       'Choose: We ___ hungry.',
       'are', 'are',
       '{"choices":["are","is","am","be"]}'::jsonb,
       true
from public.categories c
where c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id is null
      and q.mode = 'speed'
      and q.clue = 'Choose: We ___ hungry.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 1, null, 'speed',
       'The opposite of big is ___.',
       'small', 'small',
       '{"choices":["small","tall","short","wide"]}'::jsonb,
       true
from public.categories c
where c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id is null
      and q.mode = 'speed'
      and q.clue = 'The opposite of big is ___.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 1, null, 'speed',
       'Choose: She ___ English.',
       'studies', 'studies',
       '{"choices":["studies","study","studied","studying"]}'::jsonb,
       true
from public.categories c
where c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id is null
      and q.mode = 'speed'
      and q.clue = 'Choose: She ___ English.'
  );

insert into public.questions (
  category_id, difficulty_id, world_id, mode, clue,
  answer, answer_normalized, payload_json, is_active
)
select c.id, 1, null, 'speed',
       'A baby dog is a ___.',
       'puppy', 'puppy',
       '{"choices":["puppy","kitten","calf","cub"]}'::jsonb,
       true
from public.categories c
where c.code = 'vocab'
  and not exists (
    select 1 from public.questions q
    where q.world_id is null
      and q.mode = 'speed'
      and q.clue = 'A baby dog is a ___.'
  );

-- Backfill progression for existing profiles and new worlds
with first_world as (
  select id
  from public.worlds
  where is_active = true
  order by order_index asc
  limit 1
)
insert into public.progression (profile_id, world_id, world_state)
select p.id,
       w.id,
       case when w.id = first_world.id then 'active' else 'locked' end
from public.profiles p
cross join public.worlds w
left join first_world on true
where w.is_active = true
on conflict (profile_id, world_id) do nothing;

-- Economy catalog
insert into public.items (
  code, name, description, item_type, price_coins, price_gems, is_active
)
values
  (
    'hint_spark',
    'Hint Spark',
    'Reveal one helpful hint during a battle.',
    'powerup',
    40,
    0,
    true
  ),
  (
    'focus_booster',
    'Focus Booster',
    'A starter booster for future timed challenge bonuses.',
    'booster',
    120,
    0,
    true
  ),
  (
    'gold_nameplate',
    'Gold Nameplate',
    'A cosmetic profile nameplate for standout learners.',
    'cosmetic',
    0,
    6,
    true
  )
on conflict (code) do update
set name = excluded.name,
    description = excluded.description,
    item_type = excluded.item_type,
    price_coins = excluded.price_coins,
    price_gems = excluded.price_gems,
    is_active = excluded.is_active,
    updated_at = now();
