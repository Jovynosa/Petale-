CREATE DATABASE IF NOT EXISTS petale CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE petale;

CREATE TABLE IF NOT EXISTS users (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  email VARCHAR(190) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('customer','admin') NOT NULL DEFAULT 'customer',
  phone VARCHAR(40) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS categories (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS products (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  category_id INT UNSIGNED NULL,
  slug VARCHAR(100) NOT NULL UNIQUE,
  name VARCHAR(140) NOT NULL,
  description TEXT NOT NULL,
  price DECIMAL(10,2) NOT NULL,
  image_path VARCHAR(255) NOT NULL,
  badge VARCHAR(60) NULL,
  featured BOOLEAN NOT NULL DEFAULT FALSE,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_products_category FOREIGN KEY(category_id) REFERENCES categories(id) ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS inventory (
  product_id BIGINT UNSIGNED NOT NULL PRIMARY KEY,
  quantity INT UNSIGNED NOT NULL DEFAULT 0,
  low_stock_threshold INT UNSIGNED NOT NULL DEFAULT 3,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_inventory_product FOREIGN KEY(product_id) REFERENCES products(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS add_ons (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE,
  price DECIMAL(10,2) NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS wrapping_options (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE,
  price DECIMAL(10,2) NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS orders (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  order_code VARCHAR(30) NOT NULL UNIQUE,
  user_id BIGINT UNSIGNED NULL,
  customer_name VARCHAR(120) NOT NULL,
  email VARCHAR(190) NULL,
  phone VARCHAR(40) NOT NULL,
  fulfillment ENUM('Delivery','Pickup') NOT NULL,
  address VARCHAR(500) NULL,
  preferred_date DATE NOT NULL,
  preferred_time VARCHAR(30) NOT NULL DEFAULT 'Anytime',
  notes TEXT NULL,
  total DECIMAL(10,2) NOT NULL,
  status ENUM('Pending','Confirmed','Preparing','Completed') NOT NULL DEFAULT 'Pending',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_orders_user FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE SET NULL,
  INDEX idx_orders_status(status), INDEX idx_orders_created(created_at)
);

CREATE TABLE IF NOT EXISTS order_items (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  order_id BIGINT UNSIGNED NOT NULL,
  product_id BIGINT UNSIGNED NULL,
  product_name VARCHAR(140) NOT NULL,
  quantity INT UNSIGNED NOT NULL,
  unit_price DECIMAL(10,2) NOT NULL,
  wrapping_name VARCHAR(100) NOT NULL,
  wrapping_price DECIMAL(10,2) NOT NULL,
  personalized_message VARCHAR(180) NULL,
  CONSTRAINT fk_order_items_order FOREIGN KEY(order_id) REFERENCES orders(id) ON DELETE CASCADE,
  CONSTRAINT fk_order_items_product FOREIGN KEY(product_id) REFERENCES products(id) ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS order_addons (
  order_item_id BIGINT UNSIGNED NOT NULL,
  addon_name VARCHAR(100) NOT NULL,
  unit_price DECIMAL(10,2) NOT NULL,
  PRIMARY KEY(order_item_id, addon_name),
  CONSTRAINT fk_order_addons_item FOREIGN KEY(order_item_id) REFERENCES order_items(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS sales (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  order_id BIGINT UNSIGNED NOT NULL UNIQUE,
  amount DECIMAL(10,2) NOT NULL,
  recorded_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_sales_order FOREIGN KEY(order_id) REFERENCES orders(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS inquiries (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  type VARCHAR(40) NOT NULL,
  name VARCHAR(120) NOT NULL,
  email VARCHAR(190) NOT NULL,
  phone VARCHAR(40) NULL,
  event_date DATE NULL,
  venue VARCHAR(190) NULL,
  flowers VARCHAR(255) NULL,
  palette VARCHAR(255) NULL,
  budget VARCHAR(80) NULL,
  size VARCHAR(40) NULL,
  message TEXT NULL,
  status ENUM('New','In progress','Responded') NOT NULL DEFAULT 'New',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_inquiries_created(created_at), INDEX idx_inquiries_type(type)
);

INSERT IGNORE INTO categories(name) VALUES ('Soft & sweet'),('Garden mixes'),('Lilies & roses');
INSERT IGNORE INTO products(category_id,slug,name,description,price,image_path,badge,featured) VALUES
((SELECT id FROM categories WHERE name='Soft & sweet'),'blush-meadow','Blush Meadow','A just-picked little garden of blush roses, fluffy blooms and airy white daisies, tucked into a speckled paper wrap.',1350,'/assets/products/blush-meadow.jpg','little favorite',1),
((SELECT id FROM categories WHERE name='Soft & sweet'),'cotton-cloud','Cotton Cloud','A cloud-soft gathering of pale flowers, fresh greens and sweet pink details, finished with a gentle paper wrap.',1280,'/assets/products/cotton-cloud.jpg','soft & lovely',1),
((SELECT id FROM categories WHERE name='Garden mixes'),'storybook-bloom','Storybook Bloom','Pink gerberas, garden roses and tiny white blooms come together in a full, storybook-worthy bouquet.',1250,'/assets/products/storybook-bloom.jpg','made with love',1),
((SELECT id FROM categories WHERE name='Garden mixes'),'garden-party','Garden Party','A joyful mix of lilies, roses and delicate seasonal flowers wrapped in the happiest shades of blush and green.',1480,'/assets/products/garden-party.jpg','a little extra',1),
((SELECT id FROM categories WHERE name='Soft & sweet'),'lace-and-petal','Lace & Petal','Peachy pink garden flowers with a romantic lace finish. A thoughtful hello for any day of the week.',1180,'/assets/products/lace-and-petal.jpg','sweet little thing',0),
((SELECT id FROM categories WHERE name='Lilies & roses'),'moonlit-rose','Moonlit Rose','Pink lilies and roses gathered in a soft, romantic bouquet with tiny daisy-like blooms and a delicate wrap.',1580,'/assets/products/moonlit-rose.jpg','the showstopper',1),
 ((SELECT id FROM categories WHERE name='Lilies & roses'),'pink-daydream','Pink Daydream','Blush lilies, sweet gerberas and roses dressed in pastel papers for a bouquet that feels like a happy daydream.',1420,'/assets/products/pink-daydream.jpg','dreamy blooms',0),
 ((SELECT id FROM categories WHERE name='Soft & sweet'),'renaissance-blush','Renaissance Blush','Airy blush roses and garden textures arranged like a small still life from a sunlit conservatory.',1680,'/assets/products/renaissance-blush.jpg','new in',1),
 ((SELECT id FROM categories WHERE name='Garden mixes'),'peach-anthurium','Peony & Petal','Blush peonies, soft roses and white accents with a sculptural, editorial silhouette.',1780,'/assets/products/peony-pink.jpg','editorial favorite',1),
 ((SELECT id FROM categories WHERE name='Garden mixes'),'bluebell-daydream','Bluebell Daydream','A romantic blue hydrangea bouquet softened with blush roses, cream petals, and a hand-tied ribbon.',1750,'/assets/products/blue-hydrangea-daydream.jpg','just gathered',1),
 ((SELECT id FROM categories WHERE name='Garden mixes'),'moss-garden','Moss Garden','Fresh green blooms and white petals gathered in a quietly modern garden palette.',1520,'/assets/products/moss-garden.jpg','green & gentle',0),
 ((SELECT id FROM categories WHERE name='Lilies & roses'),'ivory-lily','Ivory Lily','Ivory lilies and roses wrapped in pearl-soft whites for weddings, thank-yous, and luminous milestones.',1880,'/assets/products/ivory-lily.jpg','ceremony ready',1);

 INSERT IGNORE INTO inventory(product_id,quantity,low_stock_threshold) SELECT id, CASE slug WHEN 'blush-meadow' THEN 8 WHEN 'cotton-cloud' THEN 7 WHEN 'storybook-bloom' THEN 6 WHEN 'garden-party' THEN 5 WHEN 'lace-and-petal' THEN 9 WHEN 'moonlit-rose' THEN 4 WHEN 'renaissance-blush' THEN 5 WHEN 'peach-anthurium' THEN 4 WHEN 'bluebell-daydream' THEN 4 WHEN 'moss-garden' THEN 5 WHEN 'ivory-lily' THEN 3 ELSE 6 END, 3 FROM products;
INSERT IGNORE INTO add_ons(name,price) VALUES ('Handwritten card',50),('Chocolate truffles',180),('Tiny plush bear',250);
INSERT IGNORE INTO wrapping_options(name,price) VALUES ('Kraft & twine',0),('Petal pink',50),('Garden gingham',80);
