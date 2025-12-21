-- Database: `stockly_db`
CREATE DATABASE IF NOT EXISTS `stockly_db`;
USE `stockly_db`;

-- Table: users
CREATE TABLE IF NOT EXISTS `users` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `email` VARCHAR(100) NOT NULL,
  `name` VARCHAR(100) NOT NULL,
  `password` VARCHAR(255) NOT NULL,
  `phone` VARCHAR(20) DEFAULT NULL,
  `user_code` VARCHAR(20) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Table: items
CREATE TABLE IF NOT EXISTS `items` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(100) NOT NULL,
  `code` VARCHAR(50) NOT NULL,
  `image` LONGTEXT DEFAULT NULL,
  `category` VARCHAR(50) DEFAULT NULL,
  `masuk` INT(11) DEFAULT 0,
  `keluar` INT(11) DEFAULT 0,
  `stok` INT(11) DEFAULT 0,
  `harga_jual` DOUBLE DEFAULT 0,
  `batch_number` VARCHAR(50) DEFAULT NULL,
  `expiry_date` DATE DEFAULT NULL,
  `last_updated` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Table: stock_adjustments
CREATE TABLE IF NOT EXISTS `stock_adjustments` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `item_id` INT(11) NOT NULL,
  `adjustment_type` ENUM('masuk', 'keluar', 'koreksi') NOT NULL,
  `quantity` INT(11) NOT NULL,
  `reason` VARCHAR(255) DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  FOREIGN KEY (`item_id`) REFERENCES `items`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Seed Data (Updating to include generic values where necessary)
INSERT INTO `items` (`name`, `code`, `image`, `category`, `masuk`, `keluar`, `stok`, `harga_jual`) VALUES
('Potabee barbeque 68 gr', '12468', 'lib/assets/potabee.png', 'Makanan & Minuman', 0, 5, 55, 12500),
('Dairy Milk Chocolate', '55221', 'lib/assets/dairymilk.png', 'Makanan & Minuman', 50, 10, 120, 25000),
('Susu Milo Cholate', '66255', 'lib/assets/milo.png', 'Makanan & Minuman', 20, 20, 180, 8500),
('Pocari Sweat', '53791', 'lib/assets/pocari.png', 'Makanan & Minuman', 0, 110, 10, 7500),
('Biskuit Marie Regal', '11342', 'lib/assets/marie.png', 'Makanan & Minuman', 240, 120, 120, 15000),
('Emina Bedak Tabur', '30001', 'lib/assets/emina.png', 'Kosmetik', 30, 15, 85, 35000),
('Bedak Marcks', '30002', 'lib/assets/bedak.png', 'Kosmetik', 25, 10, 65, 18000),
('Nivea Lip Balm', '30003', 'lib/assets/nivea.png', 'Kosmetik', 40, 20, 100, 22000),
('Barenbliss Lipstick', '30004', 'lib/assets/lips.png', 'Kosmetik', 15, 8, 42, 45000),
('Sunscreen Azarine 50ml SPF 50', '30005', 'lib/assets/sunscreen.png', 'Kosmetik', 35, 18, 77, 55000),
('Combi', '40001', 'lib/assets/combi.png', 'Obat-Obatan', 50, 25, 125, 28000),
('Konicare', '40002', 'lib/assets/konicare.png', 'Obat-Obatan', 60, 30, 150, 32000),
('Panadol', '40003', 'lib/assets/panadol.png', 'Obat-Obatan', 80, 40, 200, 15000),
('Minyak Telon Plus', '40004', 'lib/assets/telon.png', 'Obat-Obatan', 45, 22, 113, 25000),
('Bye Bye Fever Patch', '40005', 'lib/assets/fever.png', 'Obat-Obatan', 30, 15, 75, 18000),
('Biore Body Foam', '50001', 'lib/assets/biore.png', 'Toiletries', 55, 28, 137, 42000),
('Cetaphil Gentle Cleanser', '50002', 'lib/assets/cetaphil.png', 'Toiletries', 40, 20, 100, 125000),
('Pasta Gigi Pepsodent', '50003', 'lib/assets/odol.png', 'Toiletries', 70, 35, 175, 12000),
('Hada Labo Face Wash', '50004', 'lib/assets/labo.png', 'Toiletries', 48, 24, 120, 38000),
('Zwitsal Kids', '50005', 'lib/assets/zwitsal.png', 'Toiletries', 65, 32, 163, 28000);

