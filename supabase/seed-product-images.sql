-- Ozi Furniture product imagery
-- Free Pexels photos selected by product type. These are representative catalogue visuals.
-- Product cards do not display repetitive photo-pending labels.
-- Run against the feature branch database only.

with image_map as (
  select
    p.id as product_id,
    p.name as product_name,
    case
      -- Beds and bedroom furniture
      when p.name ilike '%bedframe%' or p.name ilike '%bed%' or p.name ilike '%headboard%'
        then 'https://images.pexels.com/photos/36887757/pexels-photo-36887757.jpeg?auto=compress&cs=tinysrgb&w=1200'
      when p.name ilike '%nightstand%' or p.name ilike '%bedside%' or p.name ilike '%drawer%' or p.name ilike '%dressing table%' or p.name ilike '%vanity%'
        then 'https://images.pexels.com/photos/6585605/pexels-photo-6585605.jpeg?auto=compress&cs=tinysrgb&w=1200'
      when p.name ilike '%wardrobe%' or p.name ilike '%closet%' or p.name ilike '%linen storage%'
        then 'https://images.pexels.com/photos/38697208/pexels-photo-38697208.jpeg?auto=compress&cs=tinysrgb&w=1200'
      when p.name ilike '%shoe cabinet%' or p.name ilike '%coat cabinet%' or p.name ilike '%storage cupboard%'
        then 'https://images.pexels.com/photos/6782465/pexels-photo-6782465.jpeg?auto=compress&cs=tinysrgb&w=1200'

      -- Living room seating
      when p.name ilike '%four-piece%' or p.name ilike '%complete four-piece%' or p.name ilike '%coordinated sofa%'
        then 'https://images.pexels.com/photos/18470963/pexels-photo-18470963.jpeg?auto=compress&cs=tinysrgb&w=1200'
      when p.name ilike '%sectional%' or p.name ilike '%l-shaped%' or p.name ilike '%u-shaped%'
        then 'https://images.pexels.com/photos/8045883/pexels-photo-8045883.jpeg?auto=compress&cs=tinysrgb&w=1200'
      when p.name ilike '%sofa%' or p.name ilike '%couch%' or p.name ilike '%loveseat%'
        then 'https://images.pexels.com/photos/32421758/pexels-photo-32421758.jpeg?auto=compress&cs=tinysrgb&w=1200'
      when p.name ilike '%armchair%' or p.name ilike '%accent chair%' or p.name ilike '%recliner%'
        then 'https://images.pexels.com/photos/7598117/pexels-photo-7598117.jpeg?auto=compress&cs=tinysrgb&w=1200'

      -- Dining furniture
      when p.name ilike '%dining chair%'
        then 'https://images.pexels.com/photos/5706134/pexels-photo-5706134.jpeg?auto=compress&cs=tinysrgb&w=1200'
      when p.name ilike '%dining%' or p.name ilike '%buffet%' or p.name ilike '%sideboard%'
        then 'https://images.pexels.com/photos/5706183/pexels-photo-5706183.jpeg?auto=compress&cs=tinysrgb&w=1200'

      -- Kitchen cabinetry
      when p.name ilike '%kitchen%' or p.name ilike '%pantry%' or p.name ilike '%oven housing%' or p.name ilike '%appliance garage%'
        then 'https://images.pexels.com/photos/14614482/pexels-photo-14614482.jpeg?auto=compress&cs=tinysrgb&w=1200'

      -- Office furniture
      when p.name ilike '%office%' or p.name ilike '%desk%' or p.name ilike '%workstation%' or p.name ilike '%reception%'
        then 'https://images.pexels.com/photos/24245782/pexels-photo-24245782.jpeg?auto=compress&cs=tinysrgb&w=1200'
      when p.name ilike '%bookcase%' or p.name ilike '%shelf%' or p.name ilike '%shelving%'
        then 'https://images.pexels.com/photos/2883049/pexels-photo-2883049.jpeg?auto=compress&cs=tinysrgb&w=1200'

      -- TV units, centre tables and living room storage
      when p.name ilike '%tv%' or p.name ilike '%media unit%' or p.name ilike '%display cabinet%'
        then 'https://images.pexels.com/photos/6020432/pexels-photo-6020432.jpeg?auto=compress&cs=tinysrgb&w=1200'
      when p.name ilike '%table%' or p.name ilike '%console%'
        then 'https://images.pexels.com/photos/5490341/pexels-photo-5490341.jpeg?auto=compress&cs=tinysrgb&w=1200'

      -- Decorative panels and dividers
      when p.name ilike '%panel%' or p.name ilike '%divider%' or p.name ilike '%mirror%'
        then 'https://images.pexels.com/photos/6970048/pexels-photo-6970048.jpeg?auto=compress&cs=tinysrgb&w=1200'
      else null
    end as image_url
  from public.products p
  where p.is_active = true
),
prepared as (
  select product_id, product_name, image_url
  from image_map
  where image_url is not null
)
insert into public.product_images (product_id, image_url, alt_text, sort_order, is_primary)
select
  product_id,
  image_url,
  product_name || ' furniture design',
  0,
  true
from prepared
where not exists (
  select 1 from public.product_images pi where pi.product_id = prepared.product_id
);

-- Photo sources are Pexels free-stock photo pages:
-- 36887757 (DOAN THANH BINH), 6585605 / 38697208 / 6782465 (Max Vakhtbovych),
-- 18470963 (Alan Antony), 8045883 (Erik Mclean), 32421758 (The Ghazi),
-- 7598117 (Max Vakhtbovych), 5706134 / 5706183 (Pavel Danilyuk),
-- 14614482 (Hiba Q. Omar), 24245782 (Curtis Adams), 2883049 (Karl Solano),
-- 6020432 (Yair Elgazar), 5490341 (Rachel Claire), 6970048 (Max Vakhtbovych).
