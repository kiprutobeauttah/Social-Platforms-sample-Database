-- Social-Platforms-sample-Database (MySQL)
-- Generated: 2025-11-07T09:50:36.115380Z

-- Drop existing tables if present (order: dependents first)
DROP TABLE IF EXISTS Notifications;
DROP TABLE IF EXISTS Likes;
DROP TABLE IF EXISTS Messages;
DROP TABLE IF EXISTS Comments;
DROP TABLE IF EXISTS Posts;
DROP TABLE IF EXISTS Friendships;
DROP TABLE IF EXISTS Users;

-- Users
CREATE TABLE Users (
  user_id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(50) NOT NULL UNIQUE,
  email VARCHAR(100) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  full_name VARCHAR(100),
  bio TEXT,
  profile_pic VARCHAR(255),
  date_joined DATETIME DEFAULT CURRENT_TIMESTAMP,
  last_active DATETIME NULL,
  is_verified BOOLEAN DEFAULT FALSE,
  location VARCHAR(100),
  website VARCHAR(255)
) ENGINE=InnoDB;

-- Posts
CREATE TABLE Posts (
  post_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  content TEXT,
  media_url VARCHAR(255),
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NULL,
  privacy ENUM('public','friends','private') DEFAULT 'public',
  likes_count INT DEFAULT 0,
  comments_count INT DEFAULT 0,
  pinned BOOLEAN DEFAULT FALSE,
  FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Comments
CREATE TABLE Comments (
  comment_id INT AUTO_INCREMENT PRIMARY KEY,
  post_id INT NOT NULL,
  user_id INT NOT NULL,
  content TEXT NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  likes_count INT DEFAULT 0,
  is_edited BOOLEAN DEFAULT FALSE,
  parent_comment_id INT NULL,
  edited_at DATETIME NULL,
  FOREIGN KEY (post_id) REFERENCES Posts(post_id) ON DELETE CASCADE,
  FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
  FOREIGN KEY (parent_comment_id) REFERENCES Comments(comment_id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- Messages
CREATE TABLE Messages (
  message_id INT AUTO_INCREMENT PRIMARY KEY,
  sender_id INT NOT NULL,
  receiver_id INT NOT NULL,
  content TEXT,
  attachment_url VARCHAR(255),
  sent_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  status ENUM('sent','delivered','seen') DEFAULT 'sent',
  conversation_id VARCHAR(100),
  is_edited BOOLEAN DEFAULT FALSE,
  edited_at DATETIME NULL,
  FOREIGN KEY (sender_id) REFERENCES Users(user_id) ON DELETE CASCADE,
  FOREIGN KEY (receiver_id) REFERENCES Users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Friendships
CREATE TABLE Friendships (
  friendship_id INT AUTO_INCREMENT PRIMARY KEY,
  requester_id INT NOT NULL,
  receiver_id INT NOT NULL,
  status ENUM('pending','accepted','blocked') DEFAULT 'pending',
  requested_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  accepted_at DATETIME NULL,
  blocked_at DATETIME NULL,
  last_interaction DATETIME NULL,
  UNIQUE KEY unique_pair (LEAST(requester_id, receiver_id), GREATEST(requester_id, receiver_id)),
  FOREIGN KEY (requester_id) REFERENCES Users(user_id) ON DELETE CASCADE,
  FOREIGN KEY (receiver_id) REFERENCES Users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Likes
CREATE TABLE Likes (
  like_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  target_type ENUM('post','comment') NOT NULL,
  target_id INT NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  reaction_type ENUM('like','love','haha','angry','sad') DEFAULT 'like',
  device_type VARCHAR(50),
  ip_address VARCHAR(50),
  FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Notifications
CREATE TABLE Notifications (
  notification_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  type ENUM('like','comment','friend_request','message','system') NOT NULL,
  triggered_by INT NULL,
  target_id INT NULL,
  message VARCHAR(255),
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  is_read BOOLEAN DEFAULT FALSE,
  link_url VARCHAR(255),
  FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
  FOREIGN KEY (triggered_by) REFERENCES Users(user_id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- Sample data inserts (small set for testing)
INSERT INTO Users (username, email, password_hash, full_name, bio, profile_pic, location, website, is_verified)
VALUES
('nyamara', 'nyamara@example.com', 'hash1', 'Nymara A.', 'Curious dev & photographer', '/img/nyamara.jpg', 'Meru, Kenya', 'https://example.com', TRUE),
('maclan', 'maclanmaclayne@gmail.com', 'hash2', 'Maclan Omondi', 'Building cool things', '/img/maclan.jpg', 'Nairobi, Kenya', NULL, FALSE),
('beauttah', 'beauttah@example.com', 'hash3', 'Beauttah Stantrah', 'AI bots & projects', '/img/beauttah.jpg', 'Meru, Kenya', 'https://beauttah.ai', TRUE);

INSERT INTO Posts (user_id, content, media_url, privacy, pinned)
VALUES
(1, 'Hello Meru! Excited to prototype SocialConnect.', NULL, 'public', FALSE),
(2, 'Just launched my new portfolio site.', 'https://example.com/shot.png', 'friends', TRUE),
(3, 'Sharing a quick AI demo video.', 'https://example.com/demo.mp4', 'public', FALSE);

INSERT INTO Comments (post_id, user_id, content)
VALUES
(1, 2, 'Nice! Would love to help test.'),
(1, 3, 'Count me in.'),
(2, 1, 'Congrats on the launch!');

INSERT INTO Messages (sender_id, receiver_id, content, conversation_id)
VALUES
(2,1,'Hey — congrats on the post!','conv_2_1'),
(1,2,'Thanks! Want to collaborate?','conv_2_1'),
(3,1,'I can help with AI integration','conv_3_1');

INSERT INTO Friendships (requester_id, receiver_id, status, accepted_at)
VALUES
(2,1,'accepted', NOW()),
(3,1,'pending', NULL);

INSERT INTO Likes (user_id, target_type, target_id, reaction_type)
VALUES
(2,'post',1,'like'),
(1,'post',2,'love'),
(3,'comment',1,'haha');

INSERT INTO Notifications (user_id, type, triggered_by, target_id, message)
VALUES
(1,'like',2,1,'Maclan liked your post'),
(1,'friend_request',3,NULL,'Beauttah sent you a friend request'),
(2,'message',1,NULL,'New message from Nymara');

-- Notes:
-- Likes table uses a polymorphic pattern (target_type + target_id). In production you may want to enforce referential integrity via triggers or split into PostLikes and CommentLikes.