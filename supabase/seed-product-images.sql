-- Ozi Furniture: representative catalogue imagery
-- Pexels photos are free to use under the Pexels license.
-- These are inspiration/reference photos, not photographs of Ozi Furniture stock.
-- Run only when approving the feature branch database update.

insert into public.product_images (product_id, image_url, alt_text, sort_order, is_primary)
select
  p.id,
  m.image_url,
  m.alt_text,
  0,
  true
from public.products p
join public.categories c on c.id = p.category_id
join (
  values
    ('Bedroom', 'https://images.pexels.com/photos/36887757/pexels-photo-36887757.jpeg?cs=srgb&dl=pexels-doan-thanh-binh-2147604563-36887757.jpg&fm=jpg', 'Bedroom furniture inspiration, including a bed and fitted wardrobe. Representative image, not an Ozi Furniture product photo. Photo by DOAN THANH BINH via Pexels.'),
    ('Wardrobes & Storage', 'https://images.pexels.com/photos/7214465/pexels-photo-7214465.jpeg?cs=srgb&dl=pexels-artbovich-7214465.jpg&fm=jpg', 'Modern wardrobe and storage inspiration. Representative image, not an Ozi Furniture product photo. Photo by Max Vakhtbovych via Pexels.'),
    ('Kitchen', 'https://images.pexels.com/photos/14614482/pexels-photo-14614482.jpeg?cs=srgb&dl=pexels-hiba-q-omar-106562569-14614482.jpg&fm=jpg', 'Modern kitchen cabinetry inspiration. Representative image, not an Ozi Furniture product photo. Photo by Hiba Q. Omar via Pexels.'),
    ('Dining', 'https://images.pexels.com/photos/3773571/pexels-photo-3773571.png?cs=srgb&dl=pexels-curtis-adams-1694007-3773571.jpg&fm=jpg', 'Dining table and chairs inspiration. Representative image, not an Ozi Furniture product photo. Photo by Curtis Adams via Pexels.'),
    ('Living Room', 'https://images.pexels.com/photos/5490341/pexels-photo-5490341.jpeg?cs=srgb&dl=pexels-rachel-claire-5490341.jpg&fm=jpg', 'Living room sofa and armchair inspiration. Representative image, not an Ozi Furniture product photo. Photo by Rachel Claire via Pexels.'),
    ('Office', 'https://images.pexels.com/photos/6670865/pexels-photo-6670865.jpeg?cs=srgb&dl=pexels-huy-quang-nguy-n-18652822-6670865.jpg&fm=jpg', 'Home office desk and shelving inspiration. Representative image, not an Ozi Furniture product photo. Photo by Huy Quang Nguyen via Pexels.'),
    ('Décor', 'https://images.pexels.com/photos/6020432/pexels-photo-6020432.jpeg?cs=srgb&dl=pexels-yair-elgazar-7861228-6020432.jpg&fm=jpg', 'TV console and media wall inspiration. Representative image, not an Ozi Furniture product photo. Photo by Yair Elgazar via Pexels.')
) as m(category_name, image_url, alt_text) on m.category_name = c.name
where p.is_active = true
  and not exists (
    select 1
    from public.product_images pi
    where pi.product_id = p.id
      and pi.image_url = m.image_url
  );
