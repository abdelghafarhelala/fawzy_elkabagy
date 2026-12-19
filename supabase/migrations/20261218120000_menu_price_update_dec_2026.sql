-- Menu price update from the client's handwritten sheets (Dec 2026).
-- Updates prices, soft-deletes items no longer on the menu, adds new items.
-- Every update/delete must match exactly one live product, otherwise the whole script aborts.
-- Source: docs/new-prices-extracted.md

begin;

create temp table _price_updates (slug text, name_en text, amount text) on commit drop;
insert into _price_updates (slug, name_en, amount) values
  ('soups', 'Fawzy Soup with Lamb Ribs', '239'), -- شوربة فوزي (ريش ضاني)
  ('soups', 'Orzo Soup', '74'), -- شوربة لسان عصفور
  ('soups', 'Cream of Chicken Soup', '89'), -- شوربة فراخ بالكريمة
  ('soups', 'Cream of Mushroom Soup', '91'), -- شوربة مشروم بالكريمة
  ('soups', 'Pigeon Soup', '65'), -- شوربة حمام
  ('soups', 'Lentil Soup', '82'), -- شوربة عدس
  ('soups', 'Knuckle Soup', '229'), -- شوربة كوارع
  ('salads', 'Green Salad', '39'), -- سلطة خضراء
  ('salads', 'Tahini', '39'), -- طحينة
  ('salads', 'Baba Ganoush', '39'), -- بابا غنوج
  ('salads', 'Cucumber Salad', '39'), -- خيار
  ('salads', 'Eggplant Salad', '39'), -- باذنجان
  ('salads', 'Garlic Dip Toum', '46'), -- ثومية
  ('salads', 'Yogurt Salad', '46'), -- زبادي
  ('salads', 'Marinated Tomatoes', '39'), -- طماطم متبلة
  ('salads', 'Coleslaw', '49'), -- كول سلو
  ('salads', 'Mixed Sliced Salads', '77'), -- ميكس سلاط شرائح
  ('salads', 'Pickles', '39'), -- مخلل
  ('salads', 'Spicy Potatoes', '47'), -- بطاطس حارة
  ('salads', 'Beetroot Salad', '47'), -- سلطة بنجر
  ('salads', 'Spicy Cheese', '47'), -- جبنه حارة
  ('salads', 'Chicken Caesar Salad', '165'), -- سيزار سلاط بالفراخ
  ('salads', 'Arugula with Mushrooms', '114'), -- جرجير بالمشروم
  ('salads', 'Fattoush', '99'), -- فتوش
  ('appetizers', 'Fawzy''s Appetizers (Mixed Stuffed Vegetables) + Cheese Samosas + Meat Samosas + Stuffed Intestines + Sausage', '419'), -- مقبلات فوزى (محشى مشكل) + سمبوسك جبنه + سمبوسك باللحم + ممبار + سجق
  ('appetizers', 'Mixed Stuffed Vegetables', '104'), -- محشى مشكل
  ('appetizers', 'Stuffed Grape Leaves', '104'), -- محشى ورق عنب
  ('appetizers', 'Stuffed Cabbage', '104'), -- محشى كرنب
  ('appetizers', 'Meat Sambousek 4 Pieces', '89'), -- سمبوسك باللحمة 4 قطع
  ('appetizers', 'Cheese Sambousek 4 Pieces', '87'), -- سمبوسك بالجبنة 4 قطع
  ('appetizers', 'Mombar', '109'), -- ممبار
  ('appetizers', 'Sausage with Pomegranate Molasses', '329'), -- سجق دبس الرمان
  ('appetizers', 'Roqaq with Minced Meat', '229'), -- رقاق باللحمة المفرومة
  ('appetizers', 'Bread Basket', '30'), -- سلة خبز
  ('grill-plates', 'Meat Parcel', '460'), -- ورقة لحمة
  ('grill-plates', 'Liver Parcel', '420'), -- ورقة كبدة
  ('grill-plates', 'Sausage Parcel', '399'), -- ورقة سجق
  ('grill-plates', 'Grilled Liver and Kidneys Parcel', '388'), -- ورقة كبده وكلاوى جريل
  ('grill-plates', 'Grilled Offal Parcel', '387'), -- ورقة مخاصى جريل
  ('grill-plates', 'Chicken Fajita', '369'), -- فاهيتا فراخ
  ('grill-plates', 'Sausage Fried with Lamb Fat', '370'), -- سجق محمر بالليه
  ('grill-plates', 'Liver Fried with Lamb Fat', '470'), -- كبده محمره بالليه
  ('grill-plates', 'Fawzy Grill Parcel', '390'), -- ورقة فوزى جريل
  ('sides', 'Rice with Vermicelli', '66'), -- أرز بالشعرية
  ('sides', 'Plain Mixed Rice', '67'), -- أرز بالخلطة ساده
  ('sides', 'Mixed Rice with Nuts and Liver', '94'), -- أرز بالخلطة مكسرات + كبده
  ('sides', 'White Rice', '66'), -- أرز ابيض
  ('sides', 'Basmati Rice', '67'), -- أرز بسمتى
  ('sides', 'Spaghetti Red Sauce', '114'), -- مكرونة اسباجتى صوص أحمر
  ('sides', 'Pasta White Sauce', '154'), -- مكرونة وايت صوص
  ('sides', 'Pasta Bolognese', '217'), -- مكرونة صوص بولونيز
  ('sides', 'Negresco Pasta', '214'), -- مكرونة نجرسكو
  ('sides', 'Oven Baked Pasta', '217'), -- مكرونة فرن
  ('sides', 'French Fries', '69'), -- بوم فريت
  ('sides', 'Sautéed Vegetables', '74'), -- خضار سوتيه
  ('sides', 'White Rice Bolognese', '169'), -- أرز ابيض بولونيز
  ('sides', 'Plain Fattah', '119'), -- فتة سادة
  ('mains', 'Escalope Pane with Rice or Potatoes', '560'), -- إسكالوب بانية مع أرز أو بطاطس
  ('mains', 'Mushroom Piccata with Rice or Potatoes', '562'), -- بيكاتا مشروم مع أرز أو بطاطس
  ('mains', 'Chicken Pane with Rice or Potatoes', '412'), -- فراخ بانية مع أرز أو بطاطس
  ('mains', 'Fillet au Poivre with Rice or Potatoes', '549'), -- فيليه بوافر مع أرز أو بطاطس
  ('mains', 'Lamb Shank Fattah', '734'), -- فتة موزة ضانى
  ('mains', 'Veal Shank with Vermicelli and Nuts', '750'), -- موزة بتلو بالشعرية والمكسرات
  ('mains', 'Lamb Shank Tanjia with Vegetable Basmati', '765'), -- طنجية موزة ضانى + أرز بسمتى بالخضار
  ('mains', 'Half Duck Orange Sauce with Red Rice', '555'), -- ½ بطة بصوص البرتقال مع أرز أحمر
  ('tajines', 'Tajine Meat with Onions', '320'), -- طاجن لحمة بالبصل
  ('tajines', 'Tajine Okra with Lamb', '320'), -- طاجن بامية باللحمة الضانى
  ('tajines', 'Tajine Oxtail with Onions', '505'), -- طاجن عكاوى بالبصل
  ('tajines', 'Tajine Ribs with Onions', '390'), -- طاجن ريش بالبصل
  ('tajines', 'Tajine Potatoes with Meat', '320'), -- طاجن بطاطس باللحمة
  ('tajines', 'Tajine Mixed Vegetables with Meat', '320'), -- طاجن خضار مشكل باللحمة
  ('tajines', 'Tajine Freekeh with Meat', '320'), -- طاجن فريك باللحمة
  ('tajines', 'Tajine Kaware', '620'), -- طاجن كوارع
  ('tajines', 'Tajine Molokhia with Meat', '320'), -- طاجن ملوخية باللحمة
  ('tajines', 'Tajine Orzo with Veal', '360'), -- طاجن لسان عصفور باللحمة البتلو
  ('tajines', 'Tajine Stuffed Rice with Pigeon', '420'), -- طاجن أرز معمر بالحمام
  ('tajines', 'Tajine Stuffed Rice with Meat', '380'), -- طاجن أرز معمر باللحمة
  ('tajines', 'Tajine Moussaka with Minced Meat', '320'), -- طاجن مسقعة باللحمة المفرومة
  ('tajines', 'Tajine Fattah Kaware', '560'), -- طاجن فتة كوارع
  ('tajines', 'Tajine Grape Leaves with Kaware', '560'), -- طاجن ورق عنب كوارع
  ('tajines', 'Tajine Grape Leaves with Oxtail', '580'), -- طاجن ورق عنب عكاوي
  ('tajines', 'Plain Stuffed Rice Tajine', '140'), -- طاجن أرز معمر سادة
  ('tajines', 'Plain Orzo Tajine', '120'), -- طاجن لسان عصفور سادة
  ('tajines', 'Plain Mixed Vegetables Tajine', '120'), -- طاجن خضار سادة
  ('tajines', 'Plain Freekeh Tajine', '120'), -- طاجن فريك سادة
  ('tajines', 'Plain Molokhia Tajine', '120'), -- طاجن ملوخية سادة
  ('tajines', 'Plain Okra Tajine', '120'), -- طاجن بامية سادة
  ('tajines', 'Plain Moussaka Tajine', '120'), -- طاجن مسقعة سادة
  ('tajines', 'Plain Potatoes Tajine', '120'), -- طاجن بطاطس ساده
  ('grills', 'Kofta (¼ kg)', '320'), -- كفتة (ربع كيلو)
  ('grills', 'Kofta (⅓ kg)', '480'), -- كفتة (ثلث كيلو)
  ('grills', 'Kofta (1 kg)', '1280'), -- كفتة (كيلو)
  ('grills', 'Tarb (¼ kg)', '320'), -- طرب (ربع كيلو)
  ('grills', 'Tarb (⅓ kg)', '480'), -- طرب (ثلث كيلو)
  ('grills', 'Tarb (1 kg)', '1280'), -- طرب (كيلو)
  ('grills', 'Veal Kebab (¼ kg)', '420'), -- كباب بتلو (ربع كيلو)
  ('grills', 'Veal Kebab (⅓ kg)', '630'), -- كباب بتلو (ثلث كيلو)
  ('grills', 'Veal Kebab (1 kg)', '1680'), -- كباب بتلو (كيلو)
  ('grills', 'Veal Ribs (⅓ kg)', '667.50'), -- ريش بتلو (ثلث كيلو)
  ('grills', 'Veal Ribs (1 kg)', '1780'), -- ريش بتلو (كيلو)
  ('grills', 'Veal Liver (¼ kg)', '400'), -- كبده بتلو (ربع كيلو)
  ('grills', 'Veal Liver (⅓ kg)', '600'), -- كبده بتلو (ثلث كيلو)
  ('grills', 'Veal Liver (1 kg)', '1600'), -- كبده بتلو (كيلو)
  ('grills', 'Lamb Kebab (¼ kg)', '420'), -- كباب ضانى (ربع كيلو)
  ('grills', 'Lamb Kebab (⅓ kg)', '630'), -- كباب ضانى (ثلث كيلو)
  ('grills', 'Lamb Kebab (1 kg)', '1680'), -- كباب ضانى (كيلو)
  ('grills', 'Lamb Kebab and Kofta (¼ kg)', '370'), -- كباب و كفتة ضانى (ربع كيلو)
  ('grills', 'Lamb Kebab and Kofta (⅓ kg)', '580'), -- كباب و كفتة ضانى (ثلث كيلو)
  ('grills', 'Lamb Kebab and Kofta (1 kg)', '1480'), -- كباب و كفتة ضانى (كيلو)
  ('grills', 'Veal Kebab and Kofta (¼ kg)', '370'), -- كباب و كفتة بتلو (ربع كيلو)
  ('grills', 'Veal Kebab and Kofta (⅓ kg)', '580'), -- كباب و كفتة بتلو (ثلث كيلو)
  ('grills', 'Veal Kebab and Kofta (1 kg)', '1480'), -- كباب و كفتة بتلو (كيلو)
  ('grills', 'Lamb Ribs (¼ kg)', '445'), -- ريش ضانى (ربع كيلو)
  ('grills', 'Lamb Ribs (⅓ kg)', '667.50'), -- ريش ضانى (ثلث كيلو)
  ('grills', 'Lamb Ribs (1 kg)', '1780'), -- ريش ضانى (كيلو)
  ('grills', 'Lamb Fillet (¼ kg)', '445'), -- فلتو ضانى (ربع كيلو)
  ('grills', 'Lamb Fillet (⅓ kg)', '667.50'), -- فلتو ضانى (ثلث كيلو)
  ('grills', 'Lamb Fillet (1 kg)', '1780'), -- فلتو ضانى (كيلو)
  ('grills', 'Sausage (¼ kg)', '320'), -- سجق (ربع كيلو)
  ('grills', 'Sausage (⅓ kg)', '480'), -- سجق (ثلث كيلو)
  ('grills', 'Sausage (1 kg)', '1280'), -- سجق (كيلو)
  ('grills', 'Beef Fillet Kandooz (⅓ kg)', '600'), -- فيلية كندوز (ثلث كيلو)
  ('grills', 'Beef Fillet Kandooz (1 kg)', '1600'), -- فيلية كندوز (كيلو)
  ('grills', 'Shish Tawook (¼ kg)', '192.50'), -- شيش طاووق (ربع كيلو)
  ('grills', 'Shish Tawook (⅓ kg)', '288.75'), -- شيش طاووق (ثلث كيلو)
  ('grills', 'Shish Tawook (1 kg)', '770'), -- شيش طاووق (كيلو)
  ('grills', 'Grilled Chicken Breasts (¼ kg)', '197.50'), -- صدور مشوية (ربع كيلو)
  ('grills', 'Grilled Chicken Breasts (⅓ kg)', '296.25'), -- صدور مشوية (ثلث كيلو)
  ('grills', 'Grilled Chicken Breasts (1 kg)', '790'), -- صدور مشوية (كيلو)
  ('grills', 'Grilled Whole Chicken', '390'), -- فرخة مشوية
  ('grills', 'Grilled Lamb Shank', '620'), -- موزة ضانى مشوية
  ('grills', 'Boneless Grilled Chicken', '470'), -- فرخة مخلية
  ('grills', 'Shish Grilled Chicken', '390'), -- فرخة شيش
  ('grills', 'Hawawshi', '180'), -- حواوشي
  ('grills', 'Pair of Quails', '340'), -- جوز سمان
  ('grills', 'Stuffed Pigeon Rice or Freekeh', '240'), -- فرد حمام محشى (أرز - فريك)
  ('grills', 'Grilled Veal Shank', '640'), -- موزة بتلو مشوية
  ('royal', 'Royal Circassian', '670'), -- الشركسية الملكية
  ('royal', 'The Golden Pottery', '720'), -- الفخارة الذهبية
  ('royal', 'The King''s Crown', '3050'), -- تاج الملك
  ('royal', 'Lamb Shoulder Zend', '2450'), -- زند ضاني
  ('royal', 'The King''s Grill', '1250'), -- شواية الملك
  ('sandwiches', 'Kofta Sandwich', '165'), -- سندوتش كفتة
  ('sandwiches', 'Tarb Sandwich', '215'), -- سندوتش طرب
  ('sandwiches', 'Veal Kebab Sandwich', '215'), -- سندوتش كباب بتلو
  ('sandwiches', 'Lamb Kebab Sandwich', '215'), -- سندوتش كباب ضانى
  ('sandwiches', 'Sausage Sandwich', '165'), -- سندوتش سجق
  ('sandwiches', 'Tawook Sandwich', '100'), -- سندوتش طاووق
  ('sandwiches', 'Grilled Breast Sandwich', '102'), -- سندوتش صدور مشوية
  ('sandwiches', 'Burger', '130'), -- برجر
  ('sandwiches', 'Liver Sandwich', '205'), -- سندوتش كبدة
  ('desserts', 'Rice Pudding', '69'), -- أرز باللبن
  ('desserts', 'Om Ali', '90'), -- أم على
  ('desserts', 'Mahalabia', '69'), -- مهلبية
  ('desserts', 'Crème Caramel', '73'), -- كريم كراميل
  ('desserts', 'Ice Cream', '95'), -- ايس كريم
  ('hot-drinks', 'Tea', '45'), -- شاى
  ('hot-drinks', 'Tea Pot', '80'), -- براد شاى
  ('hot-drinks', 'Turkish Coffee', '54'), -- قهوة تركى
  ('hot-drinks', 'French Coffee', '79'), -- قهوة فرنساوى
  ('hot-drinks', 'Herbal Tea', '45'), -- اعشاب
  ('hot-drinks', 'Espresso', '80'), -- اسبرسو
  ('hot-drinks', 'Cappuccino', '95'), -- كابتشينو
  ('hot-drinks', 'Mocha Coffee', '95'), -- موكا كافيه
  ('hot-drinks', 'Nescafe', '79'), -- نسكافيه
  ('hot-drinks', 'Hot Chocolate', '79'), -- هوت شوكلت
  ('hot-drinks', 'Latte', '90'), -- لاتيه
  ('cold-drinks', 'Small Mineral Water', '29'), -- مياه معدنيه صغيره
  ('cold-drinks', 'Soft Drink Can', '42'), -- كانز
  ('cold-drinks', 'Cola / Diet Cola', '42'), -- كولا - كولا دايت
  ('cold-drinks', 'Sprite / Pineapple', '42'), -- اسبريت - اناناس
  ('cold-drinks', 'Mango Juice', '80'), -- عصير مانجو
  ('cold-drinks', 'Guava Juice', '75'), -- عصير جوافة
  ('cold-drinks', 'Strawberry Juice', '75'), -- عصير فراولة
  ('cold-drinks', 'Orange Juice', '75'), -- عصير برتقال
  ('cold-drinks', 'Lemon Juice', '72'), -- عصير ليمون
  ('cold-drinks', 'Lemon Mint Juice', '74'), -- عصير ليمون و نعناع
  ('cold-drinks', 'Oreo Shake', '115'), -- اوريو تشيك
  ('cold-drinks', 'Iced Chocolate', '79'), -- ايس شوكلت
  ('cold-drinks', 'Sunshine', '79'), -- صن شاين
  ('cold-drinks', 'Cherry Cola', '79'), -- شيرى كولا
  ('cold-drinks', 'Smoothie', '92'), -- سموزى
  ('cold-drinks', 'Milkshake', '102'); -- ميلك تشيك

create temp table _soft_deletes (slug text, name_en text) on commit drop;
insert into _soft_deletes (slug, name_en) values
  ('tajines', 'Tajine Peas with Meat'), -- طاجن بسله باللحمة
  ('tajines', 'Tajine Zucchini Bechamel'), -- طاجن كوسة بالبشامل
  ('tajines', 'Tajine Green Beans with Meat'), -- طاجن فاصوليا خضراء باللحمة
  ('tajines', 'Tajine Freekeh with Pigeon'), -- طاجن فريك بالحمام
  ('tajines', 'Plain Peas Tajine'), -- طاجن بسله سادة
  ('tajines', 'Plain Green Beans Tajine'), -- طاجن فاصوليا خضراء سادة
  ('royal', '4G Kofta'), -- كفتة 4G
  ('royal', 'Levantine Kofta'), -- الكفتة الشامية
  ('desserts', 'Fruit Salad'), -- فروت سلاط
  ('cold-drinks', 'Berry Mix'); -- ميكس توت

-- Guard: each row must hit exactly one live (not deleted) product.
do $$
declare
  r record;
  n integer;
begin
  for r in
    select slug, name_en from _price_updates
    union all
    select slug, name_en from _soft_deletes
  loop
    select count(*) into n
    from public.products p
    join public.categories c on c.id = p.category_id
    where c.slug = r.slug and p.name_en = r.name_en and p.is_deleted = false;
    if n <> 1 then
      raise exception 'Expected 1 product for % / %, found %', r.slug, r.name_en, n;
    end if;
  end loop;
end $$;

update public.products p
set price_en = u.amount || ' EGP',
    price_ar = u.amount || ' ج.م',
    updated_at = now()
from _price_updates u, public.categories c
where c.id = p.category_id
  and c.slug = u.slug
  and p.name_en = u.name_en
  and p.is_deleted = false;

-- Soft delete (same as the admin dashboard: is_deleted + inactive + not signature).
update public.products p
set is_deleted = true,
    is_active = false,
    is_signature = false,
    updated_at = now()
from _soft_deletes d, public.categories c
where c.id = p.category_id
  and c.slug = d.slug
  and p.name_en = d.name_en
  and p.is_deleted = false;

-- New items (skipped if a live product with the same name already exists in the category).
insert into public.products (category_id, name_en, name_ar, price_en, price_ar, sort_order)
select c.id, n.name_en, n.name_ar, n.amount || ' EGP', n.amount || ' ج.م', n.sort_order
from (
  values
    ('tajines', 'Tajine Fattah with Fried Meat', 'طاجن فتة باللحمة المحمرة', '320', 31),
    ('hot-drinks', 'Hot Cider', 'هوت سيدر', '80', 12),
    ('cold-drinks', 'Yogurt (Honey - Fruits)', 'زبادي (عسل - فواكه)', '85', 18),
    ('cold-drinks', 'Mojito (Mint - Strawberry - Berry)', 'موهيتو (نعناع - فراولة - توت)', '85', 19)
) as n (slug, name_en, name_ar, amount, sort_order)
join public.categories c on c.slug = n.slug and c.is_deleted = false
where not exists (
  select 1 from public.products p
  where p.category_id = c.id and p.name_en = n.name_en and p.is_deleted = false
);

commit;
