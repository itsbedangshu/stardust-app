-- 🔔 NOTIFICATIONS SYSTEM MIGRATION

CREATE TABLE IF NOT EXISTS `notifications` (
  `notification_id` INT NOT NULL AUTO_INCREMENT,
  `user_id` INT NOT NULL,
  `title` VARCHAR(255) NOT NULL,
  `message` TEXT NOT NULL,
  `type` ENUM('SECURITY', 'VAULT', 'NOMINEE', 'SUCCESSION', 'SYSTEM') DEFAULT 'SYSTEM',
  `is_read` TINYINT(1) DEFAULT 0,
  `data` JSON DEFAULT NULL, -- Optional JSON data for frontend routing/details
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`notification_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `notifications_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
