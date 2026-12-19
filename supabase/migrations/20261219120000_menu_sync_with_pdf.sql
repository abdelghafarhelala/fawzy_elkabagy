-- Align the menu with the client's printed menu PDF (Dec 2026).
-- 12 confirmed prices, Arabic spelling as printed, smoothie flavours.
-- Each row must match exactly one live product, otherwise the whole script aborts.
-- NULL = leave that column unchanged.

begin;

create temp table _pdf_sync (slug text, match_name_en text, amount text, name_ar text,
  name_en text, description_ar text, description_en text) on commit drop;
insert into _pdf_sync values
  ('grill-plates', 'Liver Fried with Lamb Fat', '370', null, null, null, null), -- was: كبده محمره بالليه
  ('tajines', 'Plain Molokhia Tajine', '130', null, null, null, null), -- was: طاجن ملوخية سادة
  ('tajines', 'Plain Okra Tajine', '130', null, null, null, null), -- was: طاجن بامية سادة
  ('tajines', 'Plain Moussaka Tajine', '130', null, null, null, null), -- was: طاجن مسقعة سادة
  ('tajines', 'Plain Orzo Tajine', '130', null, null, null, null), -- was: طاجن لسان عصفور سادة
  ('tajines', 'Plain Mixed Vegetables Tajine', '130', null, null, null, null), -- was: طاجن خضار سادة
  ('tajines', 'Plain Freekeh Tajine', '130', null, null, null, null), -- was: طاجن فريك سادة
  ('tajines', 'Plain Potatoes Tajine', '130', null, null, null, null), -- was: طاجن بطاطس ساده
  ('cold-drinks', 'Soft Drink Can', '43', null, null, null, null), -- was: كانز
  ('cold-drinks', 'Cola / Diet Cola', '43', null, null, null, null), -- was: كولا - كولا دايت
  ('cold-drinks', 'Sprite / Pineapple', '43', null, null, null, null), -- was: اسبريت - اناناس
  ('cold-drinks', 'Smoothie', '93', null, null, 'مانجو - فراولة - توت - ميكس توت - خوخ - ليمون - نعناع', 'Mango, strawberry, berries, or mixed berries with peach, lemon and mint'), -- was: سموزى
  ('soups', 'Fawzy Soup with Lamb Ribs', null, 'شوربة فوزى (ريش ضانى)', null, null, null), -- was: شوربة فوزي (ريش ضاني)
  ('salads', 'Yogurt Salad', null, 'زبادى', null, null, null), -- was: زبادي
  ('appetizers', 'Fawzy''s Appetizers (Mixed Stuffed Vegetables) + Cheese Samosas + Meat Samosas + Stuffed Intestines + Sausage', null, 'مقبلات فوزى (محشى مشكل)', 'Fawzy''s Appetizers (Mixed Stuffed Vegetables)', null, null), -- was: مقبلات فوزى (محشى مشكل) + سمبوسك جبنه + سمبوسك باللحم + ممبار + سجق
  ('appetizers', 'Roqaq with Minced Meat', null, 'رقاق باللحمه المفرومة', null, null, null), -- was: رقاق باللحمة المفرومة
  ('tajines', 'Tajine Grape Leaves with Oxtail', null, 'طاجن ورق عنب عكاوى', null, null, null), -- was: طاجن ورق عنب عكاوي
  ('grills', 'Veal Liver (¼ kg)', null, 'كبدة بتلو (ربع كيلو)', null, null, null), -- was: كبده بتلو (ربع كيلو)
  ('grills', 'Veal Liver (⅓ kg)', null, 'كبدة بتلو (ثلث كيلو)', null, null, null), -- was: كبده بتلو (ثلث كيلو)
  ('grills', 'Veal Liver (1 kg)', null, 'كبدة بتلو (كيلو)', null, null, null), -- was: كبده بتلو (كيلو)
  ('grills', 'Lamb Kebab (¼ kg)', null, 'كباب ضاني (ربع كيلو)', null, null, null), -- was: كباب ضانى (ربع كيلو)
  ('grills', 'Lamb Kebab (⅓ kg)', null, 'كباب ضاني (ثلث كيلو)', null, null, null), -- was: كباب ضانى (ثلث كيلو)
  ('grills', 'Lamb Kebab (1 kg)', null, 'كباب ضاني (كيلو)', null, null, null), -- was: كباب ضانى (كيلو)
  ('grills', 'Lamb Kebab and Kofta (¼ kg)', null, 'كباب وكفتة ضاني (ربع كيلو)', null, null, null), -- was: كباب و كفتة ضانى (ربع كيلو)
  ('grills', 'Lamb Kebab and Kofta (⅓ kg)', null, 'كباب وكفتة ضاني (ثلث كيلو)', null, null, null), -- was: كباب و كفتة ضانى (ثلث كيلو)
  ('grills', 'Lamb Kebab and Kofta (1 kg)', null, 'كباب وكفتة ضاني (كيلو)', null, null, null), -- was: كباب و كفتة ضانى (كيلو)
  ('grills', 'Veal Kebab and Kofta (¼ kg)', null, 'كباب وكفتة بتلو (ربع كيلو)', null, null, null), -- was: كباب و كفتة بتلو (ربع كيلو)
  ('grills', 'Veal Kebab and Kofta (⅓ kg)', null, 'كباب وكفتة بتلو (ثلث كيلو)', null, null, null), -- was: كباب و كفتة بتلو (ثلث كيلو)
  ('grills', 'Veal Kebab and Kofta (1 kg)', null, 'كباب وكفتة بتلو (كيلو)', null, null, null), -- was: كباب و كفتة بتلو (كيلو)
  ('grills', 'Lamb Ribs (¼ kg)', null, 'ريش ضاني (ربع كيلو)', null, null, null), -- was: ريش ضانى (ربع كيلو)
  ('grills', 'Lamb Ribs (⅓ kg)', null, 'ريش ضاني (ثلث كيلو)', null, null, null), -- was: ريش ضانى (ثلث كيلو)
  ('grills', 'Lamb Ribs (1 kg)', null, 'ريش ضاني (كيلو)', null, null, null), -- was: ريش ضانى (كيلو)
  ('grills', 'Lamb Fillet (¼ kg)', null, 'فيلتو ضاني (ربع كيلو)', null, null, null), -- was: فلتو ضانى (ربع كيلو)
  ('grills', 'Lamb Fillet (⅓ kg)', null, 'فيلتو ضاني (ثلث كيلو)', null, null, null), -- was: فلتو ضانى (ثلث كيلو)
  ('grills', 'Lamb Fillet (1 kg)', null, 'فيلتو ضاني (كيلو)', null, null, null), -- was: فلتو ضانى (كيلو)
  ('grills', 'Beef Fillet Kandooz (⅓ kg)', null, 'فيليه كندوز (ثلث كيلو)', null, null, null), -- was: فيلية كندوز (ثلث كيلو)
  ('grills', 'Beef Fillet Kandooz (1 kg)', null, 'فيليه كندوز (كيلو)', null, null, null), -- was: فيلية كندوز (كيلو)
  ('grills', 'Grilled Lamb Shank', null, 'موزة ضاني مشوية', null, null, null), -- was: موزة ضانى مشوية
  ('grills', 'Stuffed Pigeon Rice or Freekeh', null, 'فرد حمام محشي (أرز - فريك)', null, null, null), -- was: فرد حمام محشى (أرز - فريك)
  ('hot-drinks', 'Mocha Coffee', null, 'موكا كافية', null, null, null), -- was: موكا كافيه
  ('hot-drinks', 'Nescafe', null, 'نسكافية', null, null, null), -- was: نسكافيه
  ('cold-drinks', 'Small Mineral Water', null, 'مياه معدنيه صغيرة', null, null, null), -- was: مياه معدنيه صغيره
  ('cold-drinks', 'Yogurt (Honey - Fruits)', null, 'زبادى (عسل - فواكه)', null, null, null), -- was: زبادي (عسل - فواكه)
  ('cold-drinks', 'Mojito (Mint - Strawberry - Berry)', null, 'موخيتو (نعناع - فراولة - توت)', null, null, null), -- was: موهيتو (نعناع - فراولة - توت)
  ('appetizers', 'Sausage with Pomegranate Molasses', null, 'سجق دبس الرومان', null, null, null), -- was: سجق دبس الرمان
  ('mains', 'Fillet au Poivre with Rice or Potatoes', null, 'فيلية بواقر مع أرز أو بطاطس', null, null, null), -- was: فيليه بوافر مع أرز أو بطاطس
  ('royal', 'The King''s Crown', null, null, null, 'كفتة + كباب ضانى + طرب + سجق + ريش ضانى + شيش طاووك', null); -- was: تاج الملك

do $$
declare
  r record;
  n integer;
begin
  for r in select slug, match_name_en from _pdf_sync loop
    select count(*) into n
    from public.products p
    join public.categories c on c.id = p.category_id
    where c.slug = r.slug and p.name_en = r.match_name_en and p.is_deleted = false;
    if n <> 1 then
      raise exception 'Expected 1 product for % / %, found %', r.slug, r.match_name_en, n;
    end if;
  end loop;
end $$;

update public.products p
set price_en       = coalesce(u.amount || ' EGP', p.price_en),
    price_ar       = coalesce(u.amount || ' ج.م', p.price_ar),
    name_ar        = coalesce(u.name_ar, p.name_ar),
    name_en        = coalesce(u.name_en, p.name_en),
    description_ar = coalesce(u.description_ar, p.description_ar),
    description_en = coalesce(u.description_en, p.description_en),
    updated_at     = now()
from _pdf_sync u, public.categories c
where c.id = p.category_id
  and c.slug = u.slug
  and p.name_en = u.match_name_en
  and p.is_deleted = false;

commit;
