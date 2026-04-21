-- ═══════════════════════════════════════════════════════════════════════
-- RHODOS GRILL – INITIAL SEED DATA
-- Webtimez GbR, 2026
--
-- Einmalig im Supabase SQL Editor ausführen.
-- Voraussetzung: Das Schema aus der vorherigen SQL (7 Tabellen) muss existieren.
-- Idempotent: Mehrfach-Ausführung ist sicher, bestehende Daten werden ersetzt.
-- ═══════════════════════════════════════════════════════════════════════

-- ─────────────────────────────────────────────
-- Alte Daten entfernen (saubere Neu-Befüllung)
-- ─────────────────────────────────────────────
truncate table public.menu_items       cascade;
truncate table public.menu_categories  cascade;
truncate table public.allergens        cascade;
truncate table public.site_content     cascade;
truncate table public.site_settings    cascade;
truncate table public.site_sections    cascade;

-- ═══════════════════════════════════════════════════════════════════════
-- 1. MENU CATEGORIES
-- ═══════════════════════════════════════════════════════════════════════

insert into public.menu_categories (slug, name, note, sort_order) values
  ('gyros',       'Gyrosgerichte',   null,                                                                                                   1),
  ('fleisch',     'Fleischgerichte', null,                                                                                                   2),
  ('salate',      'Salate',          null,                                                                                                   3),
  ('burger',      'Burger',          null,                                                                                                   4),
  ('schnitzel',   'Schnitzel',       null,                                                                                                   5),
  ('pasta',       'Pasta',           'Auf Wunsch überbacken +1 €',                                                                           6),
  ('pizza',       'Pizzen',          'klein Ø 20 cm: 1 € günstiger · mittel Ø 26 cm (angegebener Preis) · groß Pizza Ø 32 cm: +3,90 €',      7),
  ('vegetarisch', 'Vegetarisch',     null,                                                                                                   8),
  ('beilagen',    'Beilagen & Saucen', null,                                                                                                 9),
  ('baguettes',   'Baguettes',       null,                                                                                                  10),
  ('getraenke',   'Getränke',        '*) zuzügl. Pfand',                                                                                    11);

-- ═══════════════════════════════════════════════════════════════════════
-- 2. ALLERGENE & ZUSATZSTOFFE
-- Zahlen 1–14 = Zusatzstoffe, Buchstaben A–N = Allergene
-- ═══════════════════════════════════════════════════════════════════════

insert into public.allergens (code, name, sort_order) values
  -- Zusatzstoffe
  ('1',  'mit Farbstoff',                                      1),
  ('2',  'mit Antioxidationsmittel',                           2),
  ('3',  'mit Geschmacksverstärker',                           3),
  ('4',  'mit Konservierungsstoff',                            4),
  ('5',  'mit Phosphat',                                       5),
  ('6',  'mit Süßungsmittel',                                  6),
  ('7',  'mit Milcheiweiß',                                    7),
  ('8',  'mit Stärke',                                         8),
  ('9',  'geschwärzt',                                         9),
  ('10', 'koffeinhaltig',                                     10),
  ('11', 'mit Sojaeiweiß',                                    11),
  ('12', 'Meeresfrüchte mit gefärbtem Surimi (Fischimitat)',  12),
  ('13', 'Gyrosfleisch = Schweinefleisch',                    13),
  ('14', 'enthält Glutamat',                                  14),
  -- Allergene
  ('A',  'enthält glutenhaltiges Getreide / Weizen',          21),
  ('B',  'enthält Krebstiere',                                22),
  ('C',  'enthält Ei',                                        23),
  ('D',  'enthält Soja',                                      24),
  ('E',  'enthält Nüsse',                                     25),
  ('F',  'enthält Fisch',                                     26),
  ('G',  'enthält Milch, Laktose',                            27),
  ('H',  'enthält Schalenfrüchte',                            28),
  ('I',  'enthält Sellerie',                                  29),
  ('J',  'enthält Senf',                                      30),
  ('K',  'enthält Sesam',                                     31),
  ('L',  'enthält Sulfite',                                   32),
  ('M',  'enthält Lupine',                                    33),
  ('N',  'enthält Weichtiere',                                34);

-- ═══════════════════════════════════════════════════════════════════════
-- 3. MENU ITEMS
-- Referenzen auf Kategorien via Subquery (robust, kein UUID-Hardcoding)
-- ═══════════════════════════════════════════════════════════════════════

do $$
declare
  c_gyros       uuid;
  c_fleisch     uuid;
  c_salate      uuid;
  c_burger      uuid;
  c_schnitzel   uuid;
  c_pasta       uuid;
  c_pizza       uuid;
  c_vegetarisch uuid;
  c_beilagen    uuid;
  c_baguettes   uuid;
  c_getraenke   uuid;
begin
  select id into c_gyros       from public.menu_categories where slug = 'gyros';
  select id into c_fleisch     from public.menu_categories where slug = 'fleisch';
  select id into c_salate      from public.menu_categories where slug = 'salate';
  select id into c_burger      from public.menu_categories where slug = 'burger';
  select id into c_schnitzel   from public.menu_categories where slug = 'schnitzel';
  select id into c_pasta       from public.menu_categories where slug = 'pasta';
  select id into c_pizza       from public.menu_categories where slug = 'pizza';
  select id into c_vegetarisch from public.menu_categories where slug = 'vegetarisch';
  select id into c_beilagen    from public.menu_categories where slug = 'beilagen';
  select id into c_baguettes   from public.menu_categories where slug = 'baguettes';
  select id into c_getraenke   from public.menu_categories where slug = 'getraenke';

  -- ── GYROSGERICHTE ────────────────────────────────────────
  insert into public.menu_items (category_id, name, description, price, price_variants, allergen_codes, sort_order) values
    (c_gyros, 'Gyros',               'mit Pommes, Salat, Zwiebeln, Tzatziki',          null, '[{"label":"klein","price":11.90},{"label":"groß","price":13.90}]'::jsonb, 'G',           1),
    (c_gyros, 'Gyros',               'mit Pommes, Zwiebeln, Tzatziki',                 null, '[{"label":"klein","price":11.90},{"label":"groß","price":13.90}]'::jsonb, 'G',           2),
    (c_gyros, 'Gyros',               'mit Salat, Zwiebeln, Tzatziki',                  null, '[{"label":"klein","price":11.90},{"label":"groß","price":13.90}]'::jsonb, 'G',           3),
    (c_gyros, 'Gyros',               'mit Zwiebeln',                                   null, '[{"label":"klein","price":8.90},{"label":"groß","price":10.90}]'::jsonb,  null,          4),
    (c_gyros, 'Gyros Pita',          'im Fladenbrot mit Krautsalat, Zwiebeln, Tzatziki', 7.50, null, 'A,G',        5),
    (c_gyros, 'Rhodos Pita',         'Gyros, Tomaten, Zwiebeln, Ketchup, Senf, Pommes',  8.00, null, 'A,J',        6),
    (c_gyros, 'Pita spezial',        'Gyros, Tzatziki, Zwiebeln, Krautsalat',           7.50, null, 'A,G',        7),
    (c_gyros, 'Gyros Akropolis',     'in Metaxasoße mit Käse überbacken, 1× Beilage',  13.50, null, 'G',          8),
    (c_gyros, 'Gyros Rhodos',        'in Currysoße mit Käse überbacken, 1× Beilage',   13.50, null, 'G',          9),
    (c_gyros, 'Taxi Teller',         'Gyros, Currywurst, Pommes, Zwiebeln',            13.00, null, '4,C,D,G,I,J',10),
    (c_gyros, 'Gyros-Burger',        'Krautsalat, Zwiebeln, Tzatziki',                  6.00, null, 'A,G',       11),
    (c_gyros, 'Club-Sandwich Gyros', 'Lollo Rosso, Tomaten, Zwiebeln, Tzatziki, Pommes', 15.00, null, 'A',        12);

  -- ── FLEISCHGERICHTE ───────────────────────────────────────
  insert into public.menu_items (category_id, name, description, price, allergen_codes, sort_order) values
    (c_fleisch, 'Bratwurst',                    null,                                                    2.60, '4,C,D,G,I,J',   1),
    (c_fleisch, 'Currywurst',                   null,                                                    3.20, '4,C,D,G,I,J',   2),
    (c_fleisch, 'Jägerwurst oder Paprikawurst', null,                                                    3.50, '4,6,C,D,G,I,J', 3),
    (c_fleisch, 'Cevapcici Teller',             'Rindfleisch-Röllchen mit Pommes, Salat, Tzatziki',     11.90, 'G',             4),
    (c_fleisch, 'Frikadelle',                   null,                                                    2.50, null,            5),
    (c_fleisch, 'Schaschlikspieß',              null,                                                    6.90, null,            6),
    (c_fleisch, 'Türkische Pizza',              'mit frischem Salat',                                    5.00, 'A',             7),
    (c_fleisch, 'Türkische Pizza mit Gyros',    'mit Gyros, frischem Salat',                             9.90, 'A',             8),
    (c_fleisch, 'Hähnchenbrust',                'paniert',                                               4.90, 'A',             9),
    (c_fleisch, 'Chicken Nuggets (7 Stk.)',     null,                                                    5.90, 'A,C',          10);

  -- ── SALATE ────────────────────────────────────────────────
  insert into public.menu_items (category_id, name, description, price, price_variants, allergen_codes, sort_order) values
    (c_salate, 'Krautsalat',             null,                                                                 2.50, null, null,          1),
    (c_salate, 'Gemischter Salat',       null,                                                                 null, '[{"label":"klein","price":3.50},{"label":"mittel","price":5.70},{"label":"groß","price":8.90}]'::jsonb, null, 2),
    (c_salate, 'Bauernsalat',            null,                                                                 4.00, null, 'G',           3),
    (c_salate, 'Sahnegurken',            null,                                                                 3.00, null, 'G',           4),
    (c_salate, 'Sahnebohnen',            null,                                                                 3.00, null, 'G',           5),
    (c_salate, 'Partysalat',             null,                                                                 3.00, null, null,          6),
    (c_salate, 'Oliven',                 null,                                                                 3.50, null, '9',           7),
    (c_salate, 'Milde Peperoni',         null,                                                                 3.50, null, null,          8),
    (c_salate, 'Schafskäse',             null,                                                                 4.50, null, 'G',           9),
    (c_salate, 'Tzatziki',               null,                                                                 null, '[{"label":"klein","price":1.50},{"label":"groß","price":3.00}]'::jsonb, 'G',  10),
    (c_salate, 'Insalata di Mais',       'grüner Salat, Mais, Zwiebeln, Käse',                                 5.50, null, 'G',          11),
    (c_salate, 'Insalata di Tonno',      'grüner Salat, Thunfisch, Tomaten, Zwiebeln',                         6.20, null, 'F',          12),
    (c_salate, 'Insalata Capricciosa',   'grüner Salat, Tomaten, Gurken, Thunfisch, Schinken, Käse, Mais, Ei, Oliven', 10.50, null, '3,4,5,9,C,F,G', 13),
    (c_salate, 'Insalata Mozzarella',    'mit Mozzarella, Tomaten, Basilikum',                                 9.90, null, 'G',          14),
    (c_salate, 'Bauernsalat Spezial',    'grüner Salat, Peperoni, Zwiebeln, Tomaten, Gurken, Paprika, Oliven, Schafskäse', 11.50, null, '9,G', 15),
    (c_salate, 'Hähnchenbrustsalat',     'grüner Salat, Tomaten, Gurken, gebratene Hähnchenbruststreifen',    11.50, null, null,         16),
    (c_salate, 'Insalata La Verde',      'grüner Salat, Tomaten, Gurken, gebratene Hähnchenbruststreifen, Ei, Käse, Oliven', 11.50, null, null, 17),
    (c_salate, 'Griechenteller',         'Tzatziki, Chtipiti (pikante Schafskäsepaste), Schafskäse, gefüllte Weinblätter, milde Peperoni, Oliven', 13.50, null, '9,G', 18);

  -- ── BURGER ────────────────────────────────────────────────
  insert into public.menu_items (category_id, name, description, price, allergen_codes, sort_order) values
    (c_burger, 'Hamburger',           null,                                 3.00, 'A,K',   1),
    (c_burger, 'Cheeseburger',        null,                                 3.50, 'A,G,K', 2),
    (c_burger, 'Chickenburger',       null,                                 3.50, 'A,K',   3),
    (c_burger, 'Hamburger Menü',      '2 Hamburger mit Pommes, Salat',      9.90, 'A,K',   4),
    (c_burger, 'Chickenburger Menü',  '2 Chickenburger mit Pommes, Soße',   9.90, 'A,K',   5);

  -- ── SCHNITZEL ─────────────────────────────────────────────
  insert into public.menu_items (category_id, name, description, price, allergen_codes, sort_order) values
    (c_schnitzel, 'Schnitzel Wiener Art', null,                                            6.50, 'A,C',     1),
    (c_schnitzel, 'Jägerschnitzel',        null,                                           7.50, '4,6',     2),
    (c_schnitzel, 'Paprikaschnitzel',      null,                                           7.50, '4,6',     3),
    (c_schnitzel, 'Hawaiischnitzel',       'mit Ananas, Schinken, Käse überbacken',        8.90, '3,4,5,G', 4),
    (c_schnitzel, 'Rahmschnitzel',         'mit Pilzrahmsoße',                             8.90, 'I,J',     5),
    (c_schnitzel, 'Mailänderschnitzel',    'mit Bolognesesoße, Käse überbacken',           8.90, 'G',       6);

  -- ── PASTA ─────────────────────────────────────────────────
  insert into public.menu_items (category_id, name, description, price, allergen_codes, sort_order) values
    -- Spaghetti
    (c_pasta, 'Spaghetti Napoli',        'mit Tomatensoße',                                       6.50, 'A',               1),
    (c_pasta, 'Spaghetti Aglio e Olio',  'Olivenöl, Petersilie, Knoblauch (scharf)',              7.50, 'A',               2),
    (c_pasta, 'Spaghetti Bolognese',     'Rinderhackfleischsoße',                                 8.90, null,              3),
    (c_pasta, 'Spaghetti Carbonara',     'Schinken oder Speck, Sahnesoße, Ei',                    8.90, '3,4,5,A,C,G',     4),
    (c_pasta, 'Spaghetti Amatriciana',   'Speck, Zwiebeln, Knoblauch, Tomatensoße, scharfe Peperoni', 8.90, 'A',           5),
    (c_pasta, 'Spaghetti Frutti di Mare','Meeresfrüchte, Knoblauch, Tomatensoße',                 9.90, 'B,N',             6),
    -- Rigatoni
    (c_pasta, 'Rigatoni Gratinati',      'Schinken, Pilze, Erbsen, Rinderhackfleischsoße (überbacken)', 9.90, '3,4,5,G,H', 10),
    (c_pasta, 'Rigatoni Alla Panna',     'Schinken, Sahnesoße',                                   8.90, '3,4,5,G',        11),
    (c_pasta, 'Rigatoni 4 Formaggi',     '4 Käsesorten, Sahnesoße (überbacken)',                  9.90, 'A,G',            12),
    (c_pasta, 'Rigatoni Palermo',        'Hähnchenbrust, Pilze, Sahnesoße',                      10.00, 'A,G',            13),
    (c_pasta, 'Rigatoni Venezia',        'Pilze, Spinat, Rinderhackfleisch',                      9.50, 'A',              14),
    (c_pasta, 'Rigatoni Bolognese',      'mit Rinderhackfleischsoße',                             8.90, 'A',              15),
    -- Tortellini
    (c_pasta, 'Tortellini Alla Panna',   'Schinken, Sahnesoße (überbacken)',                      9.50, '3,4,5,A,G',      20),
    (c_pasta, 'Tortellini Al Forno',     'Schinken, Pilze, Sahnesoße (überbacken)',              10.50, '3,4,5,A,G',      21),
    (c_pasta, 'Tortellini Della Casa',   'Spinat, Pilze, Knoblauch, Tomatensoße',                 9.90, 'A',              22),
    (c_pasta, 'Akropolis-Nudeln',        'Gyros, Tomatensoße (überbacken)',                      10.90, 'A,G',            23),
    (c_pasta, 'Lasagne',                 'Rinderhackfleischsoße (überbacken)',                   10.50, 'A,G',            24);

  -- ── PIZZA ─────────────────────────────────────────────────
  insert into public.menu_items (category_id, name, description, price, allergen_codes, sort_order) values
    (c_pizza, 'Margherita',     'Tomatensauce, Käse, Oregano',                                6.50, 'A,G',              1),
    (c_pizza, 'Salami',         'Salami',                                                     8.00, '2,3,4,5,A,G',      2),
    (c_pizza, 'Funghi',         'frische Pilze',                                              8.00, 'A,G',              3),
    (c_pizza, 'Spinaci',        'Spinat, Knoblauch',                                          8.00, 'A,G',              4),
    (c_pizza, 'Prosciutto',     'Vorderschinken',                                             8.00, '3,4,5,A,G',        5),
    (c_pizza, 'Hawaii',         'Vorderschinken, Ananas',                                     9.00, '3,4,5,A,G',        6),
    (c_pizza, 'Diavolo',        'Salami, Zwiebeln, scharfe Peperoni',                         9.00, '2,3,4,5,A,G',      7),
    (c_pizza, 'Milano',         'Spinat, frische Pilze, Knoblauch',                           9.00, 'A,G',              8),
    (c_pizza, 'Tonno',          'Thunfisch',                                                  9.00, 'A,F,G',            9),
    (c_pizza, 'Choriatiki',     'fr. Tomaten, Oliven, Fetakäse, rote Zwiebeln, Peperoni',    11.50, '9,A,G',           10),
    (c_pizza, 'Mozzarella',     'Mozzarella und frische Tomaten',                             9.50, 'A,G',             11),
    (c_pizza, 'Vegetarisch',    'Spinat, frische Pilze, Paprika, Artischocken',               9.00, 'A,G',             12),
    (c_pizza, 'Greko',          'frische Tomaten, Schafskäse, Zwiebeln',                      9.50, 'A,G',             13),
    (c_pizza, 'Kreta',          'Spinat, Shrimps, Knoblauch',                                 9.50, 'A,B,G',           14),
    (c_pizza, 'Akropolis',      'Thunfisch, Schinken, Salami, Pilze, Paprika',                9.50, '2,3,4,5,A,F,G',   15),
    (c_pizza, 'Frutti di Mare', 'Meeresfrüchte, Knoblauch',                                   9.50, 'A,B,G,N',         16),
    (c_pizza, 'Gyros',          'mit Gyros, Champignons, Zwiebeln',                           9.90, 'A,G',             17),
    (c_pizza, 'Calzone',        'Vorderschinken, Salami, Pilze, Peperoni',                    9.50, '2,3,4,5,A,G',     18),
    (c_pizza, 'Calzone Spezial','Gyros, Salami, Pilze, Peperoni, Zwiebeln',                  10.90, '2,3,4,5,A,G',     19),
    (c_pizza, 'Partyblech (40 × 60 cm)', 'mit 3 Zutaten Ihrer Wahl (bitte vorbestellen)',    30.00, 'A,G',             20);

  -- ── VEGETARISCH ───────────────────────────────────────────
  insert into public.menu_items (category_id, name, description, price, allergen_codes, sort_order) values
    (c_vegetarisch, 'Pita Saganaki',        'paniert und frittiert',                                                    7.50, 'A',   1),
    (c_vegetarisch, 'Portion Saganaki',     'Feta paniert und frittiert',                                               8.00, 'A,G', 2),
    (c_vegetarisch, 'Gemüse-Befteki Burger',null,                                                                       5.50, 'A,K', 3),
    (c_vegetarisch, 'Gemüse-Box',           'Gemüsebällchen, Tomatenbällchen, Käsebällchen, Tzatziki',                 8.50, 'G',   4),
    (c_vegetarisch, 'Veggi Pita',           'frischer Salat, Tzatziki',                                                 5.50, 'A,G', 5);

  -- ── BEILAGEN & SAUCEN ─────────────────────────────────────
  insert into public.menu_items (category_id, name, description, price, price_variants, allergen_codes, sort_order) values
    (c_beilagen, 'Pommes',                                   null,                                null, '[{"label":"klein","price":2.50},{"label":"groß","price":3.50}]'::jsonb, null, 1),
    (c_beilagen, 'Pizzabrötchen (6 Stück)',                  'mit hausgemachter Kräuterbutter',   2.50, null, 'A,G', 2),
    (c_beilagen, 'Mayo, Ketchup oder Currysoße',             'separat, je 0,20 € Aufpreis',       0.60, null, 'C,6', 3),
    (c_beilagen, 'Jägersoße oder Paprikasoße',               null,                                1.00, null, '4,6', 4),
    (c_beilagen, 'Pilzrahmsoße',                             null,                                2.50, null, 'I,J', 5),
    (c_beilagen, 'Tzatziki (Sauce)',                         'gilt nur auf die bestellten Gerichte', 0.70, null, 'G',  6);

  -- ── BAGUETTES ─────────────────────────────────────────────
  insert into public.menu_items (category_id, name, description, price, allergen_codes, sort_order) values
    (c_baguettes, 'Baguette mit Käse',                     null, 4.00, 'A,G',           1),
    (c_baguettes, 'Baguette mit Käse, Schinken, Salami',   null, 4.80, '2,3,4,5,A,G',   2),
    (c_baguettes, 'Baguette mit Tomaten, Mozzarella',      null, 4.80, 'A,G',           3),
    (c_baguettes, 'Baguette mit Käse, Schinken, Ei',       null, 4.80, '3,4,5,A,C,G',   4),
    (c_baguettes, 'Baguette mit Käse, Thunfisch, Zwiebeln',null, 4.80, 'A,F,G',         5),
    (c_baguettes, 'Baguette mit Käse, Schinken, Ananas',   null, 4.80, '3,4,5,A,C,G',   6);

  -- ── GETRÄNKE ──────────────────────────────────────────────
  insert into public.menu_items (category_id, name, description, price, price_variants, allergen_codes, sort_order) values
    -- Alkoholfrei
    (c_getraenke, 'Coca Cola, Cola Light, Fanta, Sprite (Flasche)*', null, null, '[{"label":"0,33 l","price":2.50},{"label":"1,00 l","price":2.90}]'::jsonb, null, 1),
    (c_getraenke, 'Mezzo Mix (Flasche)*',        null, null, '[{"label":"0,33 l","price":2.60}]'::jsonb, null, 2),
    (c_getraenke, 'Mineralwasser (Flasche)*',    null, null, '[{"label":"0,33 l","price":2.50}]'::jsonb, null, 3),
    (c_getraenke, 'Malzbier (Flasche)*',         null, null, '[{"label":"0,33 l","price":2.50}]'::jsonb, null, 4),
    (c_getraenke, 'Gösser Radler',               null, null, '[{"label":"0,33 l","price":3.00}]'::jsonb, null, 5),
    (c_getraenke, 'Faßbrause',                   null, null, '[{"label":"0,33 l","price":3.00}]'::jsonb, null, 6),
    (c_getraenke, 'Multivitaminsaft',            null, null, '[{"label":"0,5 l","price":2.80}]'::jsonb,  null, 7),
    -- Alkoholisch
    (c_getraenke, 'Kölsch (Früh, Reissdorf oder Gaffel)*', null, null, '[{"label":"0,50 l","price":2.70}]'::jsonb, null, 20),
    (c_getraenke, 'Pils (Bitburger oder Becks)*', null, null, '[{"label":"0,50 l","price":2.70}]'::jsonb, null, 21),
    (c_getraenke, 'Mythos Bier',                  null, null, '[{"label":"0,33 l","price":3.00}]'::jsonb, null, 22),
    (c_getraenke, 'Retzina',                     'Griechischer Harzwein', null, '[{"label":"0,50 l","price":5.50}]'::jsonb, null, 23),
    (c_getraenke, 'Weißwein',                     null, null, '[{"label":"Glas","price":4.00}]'::jsonb,  null, 24),
    (c_getraenke, 'Rotwein',                      null, null, '[{"label":"Glas","price":4.00}]'::jsonb,  null, 25),
    (c_getraenke, 'Ouzo',                         null, null, '[{"label":"kleine Flasche 4 cl","price":3.00}]'::jsonb, null, 26);

end $$;

-- ═══════════════════════════════════════════════════════════════════════
-- 4. SITE CONTENT (Texte)
-- Gruppen: nav, info_bar, hero, menu, about, team, history,
--          reviews, hours, contact, legal, footer
-- ═══════════════════════════════════════════════════════════════════════

insert into public.site_content (key, value, label, content_type, group_name, sort_order) values
  -- META
  ('meta_title',        'Rhodos Grill – Griechischer Imbiss Köln-Rodenkirchen', 'Meta Title (Browser-Tab)',     'text',     'meta',     1),
  ('meta_description',  'Rhodos Grill – Griechische Küche in Köln-Rodenkirchen. Frische Zutaten, Gyros vom Grill, hausgemachte Saucen. Weißer Str. 43, 50996 Köln. Kein Lieferservice.', 'Meta Description (Google-Snippet)', 'textarea', 'meta', 2),
  ('og_title',          'Rhodos Grill – Griechischer Imbiss Köln',              'Social-Media Titel',            'text',     'meta',     3),
  ('og_description',    'Echte griechische Küche in Köln-Rodenkirchen. Kein Lieferservice – nur frisch vor Ort.', 'Social-Media Beschreibung', 'textarea', 'meta', 4),

  -- INFO BAR (oben unter Navigation)
  ('info_bar_text',     'Kein Lieferservice · Bestellung ausschließlich vor Ort oder zur Abholung · Herzlich willkommen in Köln-Rodenkirchen', 'Info-Leiste oben', 'textarea', 'info_bar', 1),

  -- HERO
  ('hero_label',        'Griechischer Imbiss · Köln-Rodenkirchen',               'Hero-Eyebrow (über Titel)',   'text',     'hero',     1),
  ('hero_title',        'Rhodos',                                                'Hero-Haupttitel',              'text',     'hero',     2),
  ('hero_subtitle',     'Grill',                                                 'Hero-Untertitel',              'text',     'hero',     3),
  ('hero_address',      'Weißer Str. 43 · 50996 Köln · Herzlich willkommen',     'Hero-Adresszeile',             'text',     'hero',     4),
  ('hero_cta',          'Zur Speisekarte',                                        'Button-Beschriftung',          'text',     'hero',     5),

  -- SPEISEKARTE
  ('menu_eyebrow',      'Unsere Küche',                                           'Speisekarte Eyebrow',          'text',     'menu',     1),
  ('menu_title',        'Speisekarte',                                            'Speisekarte Überschrift',      'text',     'menu',     2),
  ('menu_notice',       'Alle Preise inkl. MwSt. · Speisekarte kann saisonal abweichen – bitte vor Ort erfragen · <strong>Kein Lieferservice</strong> – Abholung jederzeit möglich', 'Hinweis über Speisekarte', 'html', 'menu', 3),
  ('menu_footnote',     'Alle Preise inkl. MwSt. · Kein Lieferservice · Speisekarte kann saisonal abweichen', 'Fußnote unter Speisekarte', 'text', 'menu', 4),
  ('allergens_intro',   'Die kleinen Ziffern und Buchstaben hinter den Gerichten kennzeichnen enthaltene Zusatzstoffe und Allergene.', 'Einleitung Allergen-Liste', 'textarea', 'menu', 5),

  -- EINBLICKE (Galerie)
  ('gallery_eyebrow',   'Aus unserer Küche',                                      'Galerie Eyebrow',              'text',     'gallery',  1),
  ('gallery_title',     'Einblicke',                                              'Galerie Überschrift',          'text',     'gallery',  2),
  ('gallery_note',      'Eigene Fotos folgen – Platzhalter werden durch echte Aufnahmen ersetzt', 'Hinweis unter der Galerie', 'text', 'gallery', 3),

  -- ÜBER UNS
  ('about_eyebrow',     'Wer wir sind',                                           'Über-Uns Eyebrow',             'text',     'about',    1),
  ('about_pullquote',   'Griechisch kochen ist bei uns keine Arbeit — es ist eine Leidenschaft, die wir täglich mit vollem Herzen leben.', 'Zitat (groß)', 'textarea', 'about', 2),
  ('about_p1',          'Der Rhodos Grill steht für echte griechische Küche, die nicht aus der Dose kommt. Frische Zutaten, hausgemachte Saucen und das Handwerk der alten Schule — das ist unsere Philosophie.', 'Absatz 1', 'textarea', 'about', 3),
  ('about_p2',          'Wir kochen für Menschen, die Essen noch wirklich schmecken wollen. Kein Schnickschnack, keine halben Sachen. Nur das Beste vom Grill.', 'Absatz 2', 'textarea', 'about', 4),
  ('about_p3',          'Unser Lokal ist klein, unser Team überschaubar — und genau das macht den Unterschied. Bei uns kennt man sich, grüßt sich, und kehrt gern wieder.', 'Absatz 3', 'textarea', 'about', 5),

  -- TEAM
  ('team_eyebrow',      'Das Team',                                               'Team Eyebrow',                 'text',     'team',     1),
  ('team_title',        'Die Gründer',                                             'Team Überschrift',             'text',     'team',     2),
  ('team_member_1_name','[Name Gründer 1]',                                        'Gründer 1 – Name',             'text',     'team',     10),
  ('team_member_1_role','Gründer & Küchenchef',                                    'Gründer 1 – Rolle',            'text',     'team',     11),
  ('team_member_1_bio', '[Platzhalter – Hier kommt die Geschichte des ersten Gründers. Woher kommt er, was treibt ihn an, welche Erfahrungen hat er in der Gastronomie gesammelt? Was bedeutet ihm griechisches Kochen persönlich?]', 'Gründer 1 – Bio', 'textarea', 'team', 12),
  ('team_member_2_name','[Name Gründer 2]',                                        'Gründer 2 – Name',             'text',     'team',     20),
  ('team_member_2_role','Gründer & Geschäftsführung',                              'Gründer 2 – Rolle',            'text',     'team',     21),
  ('team_member_2_bio', '[Platzhalter – Hier kommt die Geschichte des zweiten Gründers. Was ist seine Rolle im Betrieb, welche Werte trägt er ins Restaurant, wie hat sich die Zusammenarbeit mit dem ersten Gründer entwickelt?]', 'Gründer 2 – Bio', 'textarea', 'team', 22),

  -- GESCHICHTE
  ('history_eyebrow',   'Unsere Wurzeln',                                          'Geschichte Eyebrow',           'text',     'history',  1),
  ('history_title',     'Geschichte',                                              'Geschichte Überschrift',       'text',     'history',  2),
  ('history_1_year',    '[Jahr] — Die Idee',                                       'Geschichte 1 – Jahr',          'text',     'history',  10),
  ('history_1_text',    '[Platzhalter – Wie entstand die Idee zum Rhodos Grill? Was hat die beiden Gründer dazu bewogen, sich in Köln-Rodenkirchen niederzulassen?]', 'Geschichte 1 – Text', 'textarea', 'history', 11),
  ('history_2_year',    '[Jahr] — Die Eröffnung',                                  'Geschichte 2 – Jahr',          'text',     'history',  20),
  ('history_2_text',    '[Platzhalter – Wie verlief die Eröffnung? Was waren die ersten Eindrücke, die ersten Gäste, die ersten besonderen Momente?]', 'Geschichte 2 – Text', 'textarea', 'history', 21),
  ('history_3_year',    '[Jahr] — Stammkundschaft & Wachstum',                     'Geschichte 3 – Jahr',          'text',     'history',  30),
  ('history_3_text',    '[Platzhalter – Wie entwickelte sich das Restaurant? Welche Meilensteine gab es? Wie entstand die treue Stammkundschaft?]', 'Geschichte 3 – Text', 'textarea', 'history', 31),
  ('history_4_year',    'Heute — Rhodos Grill',                                    'Geschichte 4 – Jahr',          'text',     'history',  40),
  ('history_4_text',    'Heute steht der Rhodos Grill für das, was er von Anfang an war: ein Ort der echten Gastfreundschaft, des guten Geschmacks und der griechischen Seele. Weißer Str. 43 — unser Zuhause, Ihr Lieblingsgrieche.', 'Geschichte 4 – Text', 'textarea', 'history', 41),

  -- REZENSIONEN
  ('reviews_eyebrow',   'Was Gäste sagen',                                         'Rezensionen Eyebrow',          'text',     'reviews',  1),
  ('reviews_title',     'Rezensionen',                                             'Rezensionen Überschrift',      'text',     'reviews',  2),

  -- ÖFFNUNGSZEITEN
  ('hours_eyebrow',     'Wann wir für Sie da sind',                                'Öffnungszeiten Eyebrow',       'text',     'hours',    1),
  ('hours_title',       'Öffnungszeiten',                                          'Öffnungszeiten Überschrift',   'text',     'hours',    2),
  ('hours_monday',      '11:30 – 21:00',                                           'Montag',                       'text',     'hours',    10),
  ('hours_tuesday',     '11:30 – 21:00',                                           'Dienstag',                     'text',     'hours',    11),
  ('hours_wednesday',   '11:30 – 21:00',                                           'Mittwoch',                     'text',     'hours',    12),
  ('hours_thursday',    '11:30 – 21:00',                                           'Donnerstag',                   'text',     'hours',    13),
  ('hours_friday',      '11:30 – 21:00',                                           'Freitag',                      'text',     'hours',    14),
  ('hours_saturday',    '13:00 – 21:00',                                           'Samstag',                      'text',     'hours',    15),
  ('hours_sunday',      '13:00 – 21:00',                                           'Sonntag',                      'text',     'hours',    16),
  ('no_delivery_title', 'Kein Lieferservice',                                      'Hinweis-Titel "Kein Lieferservice"', 'text', 'hours', 20),
  ('no_delivery_text',  'Wir liefern nicht nach Hause. Besuchen Sie uns gerne direkt in Köln-Rodenkirchen oder bestellen Sie telefonisch zur Abholung. Frisch genießt man am besten vor Ort.', 'Hinweistext "Kein Lieferservice"', 'textarea', 'hours', 21),

  -- KONTAKT
  ('contact_eyebrow',   'Finden Sie uns',                                          'Kontakt Eyebrow',              'text',     'contact',  1),
  ('contact_title',     'Kontakt & Anfahrt',                                       'Kontakt Überschrift',          'text',     'contact',  2),
  ('contact_address',   'Weißer Str. 43<br>50996 Köln-Rodenkirchen',               'Adresse',                      'html',     'contact',  3),
  ('contact_hours',     'Mo – Fr: 11:30 – 21:00 Uhr<br>Sa – So: 13:00 – 21:00 Uhr','Öffnungszeiten (Zusammenfassung)','html',   'contact',  4),
  ('contact_phone',     '0221 35 11 11',                                           'Telefon (Anzeige)',            'phone',    'contact',  5),
  ('contact_phone_link','+492213511111',                                           'Telefon (Link-Format)',        'phone',    'contact',  6),
  ('contact_email',     '',                                                        'E-Mail-Adresse',               'email',    'contact',  7),
  ('contact_ordering',  'Ausschließlich vor Ort oder telefonisch zur Abholung.<br>Kein Lieferservice.', 'Bestell-Hinweis', 'html', 'contact', 8),
  ('contact_maps_url',  'https://www.google.com/maps/place/Rhodos+Grill/@50.888225,6.9984213,721m', 'Google-Maps-Link', 'url', 'contact', 9),

  -- FOOTER
  ('footer_address',    'Weißer Str. 43 · 50996 Köln-Rodenkirchen · Kein Lieferservice', 'Footer-Adresszeile', 'text', 'footer', 1),
  ('footer_copyright',  '© 2026 Rhodos Grill · Griechischer Imbiss Köln',          'Footer-Copyright',             'text',     'footer',   2),

  -- IMPRESSUM
  ('legal_owner_name',  '[Vollständiger Name des Inhabers]',                       'Inhaber-Name (Impressum)',     'text',     'legal',    1),
  ('legal_tax_id',      '[Steuernummer oder USt-IdNr. eintragen]',                 'Steuernummer / USt-IdNr.',     'text',     'legal',    2),
  ('legal_responsible', '[Name des Verantwortlichen]',                             'Verantwortlich § 55 RStV',     'text',     'legal',    3);

-- ═══════════════════════════════════════════════════════════════════════
-- 5. SITE SETTINGS (Design-Tokens)
-- Farben entsprechen exakt den CSS-Variablen in der HTML
-- ═══════════════════════════════════════════════════════════════════════

insert into public.site_settings (key, value, setting_type, label, group_name, sort_order) values
  -- Farben
  ('color_bg',         '#111111',                 'color', 'Hintergrund (dunkel)',        'colors',     1),
  ('color_surface',    '#191919',                 'color', 'Karten-Hintergrund',          'colors',     2),
  ('color_surface_2',  '#1f1f1f',                 'color', 'Karten-Hintergrund (hover)',  'colors',     3),
  ('color_accent',     '#556b2f',                 'color', 'Akzentfarbe (Olivgrün)',      'colors',     4),
  ('color_accent_dim', '#3e4d22',                 'color', 'Akzentfarbe (gedämpft)',      'colors',     5),
  ('color_white',      '#f4f2ec',                 'color', 'Textfarbe (hell)',            'colors',     6),
  -- Schriften
  ('font_display',     'Cormorant Garamond',      'font',  'Display-Schrift (Titel)',     'typography', 10),
  ('font_body',        'Work Sans',               'font',  'Body-Schrift (Fließtext)',    'typography', 11);

-- ═══════════════════════════════════════════════════════════════════════
-- 6. SITE SECTIONS (Sichtbarkeit)
-- ═══════════════════════════════════════════════════════════════════════

insert into public.site_sections (key, name, is_visible, sort_order) values
  ('hero',            'Startbereich (Hero)',           true,  1),
  ('info_bar',        'Info-Leiste oben',              true,  2),
  ('speisekarte',     'Speisekarte',                   true,  3),
  ('einblicke',       'Galerie (Einblicke)',           true,  4),
  ('ueber_uns',       'Über uns',                      true,  5),
  ('team',            'Team / Gründer',                true,  6),
  ('geschichte',      'Geschichte / Zeitleiste',       true,  7),
  ('rezensionen',     'Rezensionen',                   true,  8),
  ('oeffnungszeiten', 'Öffnungszeiten',                true,  9),
  ('kontakt',         'Kontakt & Anfahrt',             true, 10);

-- ═══════════════════════════════════════════════════════════════════════
-- ENDE – Seed erfolgreich, wenn "Success. No rows returned." erscheint.
-- ═══════════════════════════════════════════════════════════════════════
