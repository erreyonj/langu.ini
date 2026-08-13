-- Optional seed data mirroring ios seed JSON. Safe to re-run (fixed UUIDs).

insert into public.vocab_items (id, word, gloss_en, pos, tags, difficulty, example) values
  ('11111111-1111-1111-1111-111111111101', 'agua', 'water', 'noun', array['drink','basic'], 0, 'Quiero agua.'),
  ('11111111-1111-1111-1111-111111111102', 'pan', 'bread', 'noun', array['food','basic'], 0, 'El pan está fresco.'),
  ('11111111-1111-1111-1111-111111111103', 'casa', 'house', 'noun', array['place','basic'], 0, 'Mi casa es azul.'),
  ('11111111-1111-1111-1111-111111111104', 'amigo', 'friend', 'noun', array['people'], 1, 'Mi amigo vive cerca.'),
  ('11111111-1111-1111-1111-111111111105', 'café', 'coffee', 'noun', array['drink','food'], 1, 'Quiero café, por favor.'),
  ('11111111-1111-1111-1111-111111111106', 'libro', 'book', 'noun', array['school'], 1, 'Leo un libro.'),
  ('11111111-1111-1111-1111-111111111107', 'playa', 'beach', 'noun', array['place','travel'], 2, 'Vamos a la playa.'),
  ('11111111-1111-1111-1111-111111111108', 'estación', 'station / season', 'noun', array['travel'], 2, 'La estación está lejos.')
on conflict (id) do nothing;

insert into public.verbs (id, infinitive, gloss_en, irregular) values
  ('22222222-2222-2222-2222-222222222201', 'querer', 'to want', true),
  ('22222222-2222-2222-2222-222222222202', 'tener', 'to have', true),
  ('22222222-2222-2222-2222-222222222203', 'beber', 'to drink', false),
  ('22222222-2222-2222-2222-222222222204', 'hablar', 'to speak', false),
  ('22222222-2222-2222-2222-222222222205', 'comer', 'to eat', false)
on conflict (id) do nothing;

insert into public.verb_conjugations (id, verb_id, tense, person, form) values
  ('33333333-3333-3333-3333-333333333301', '22222222-2222-2222-2222-222222222201', 'present', 'yo', 'quiero'),
  ('33333333-3333-3333-3333-333333333302', '22222222-2222-2222-2222-222222222201', 'present', 'tú', 'quieres'),
  ('33333333-3333-3333-3333-333333333303', '22222222-2222-2222-2222-222222222202', 'present', 'yo', 'tengo'),
  ('33333333-3333-3333-3333-333333333304', '22222222-2222-2222-2222-222222222203', 'present', 'yo', 'bebo'),
  ('33333333-3333-3333-3333-333333333305', '22222222-2222-2222-2222-222222222204', 'present', 'yo', 'hablo'),
  ('33333333-3333-3333-3333-333333333306', '22222222-2222-2222-2222-222222222205', 'present', 'yo', 'como'),
  ('33333333-3333-3333-3333-333333333307', '22222222-2222-2222-2222-222222222201', 'preterite', 'yo', 'quise'),
  ('33333333-3333-3333-3333-333333333308', '22222222-2222-2222-2222-222222222204', 'preterite', 'yo', 'hablé')
on conflict (id) do nothing;

insert into public.catchphrase_cards (id, prompt_text, answer_tokens, taboo_tokens, difficulty) values
  ('44444444-4444-4444-4444-444444444401', 'Cold drink from the tap — in Spanish', array['agua'], array['water','H2O'], 0),
  ('44444444-4444-4444-4444-444444444402', 'Where you live — Spanish noun', array['casa'], array['house','home'], 0),
  ('44444444-4444-4444-4444-444444444403', 'Morning hot drink — Spanish', array['café','cafe'], array['coffee'], 1),
  ('44444444-4444-4444-4444-444444444404', 'Say you want water politely', array['quiero','agua','por favor'], array['want','water','please'], 1),
  ('44444444-4444-4444-4444-444444444405', 'A person you like hanging out with', array['amigo','amiga'], array['friend','buddy'], 1),
  ('44444444-4444-4444-4444-444444444406', 'Sandy place by the ocean', array['playa'], array['beach','ocean','sand'], 2)
on conflict (id) do nothing;
