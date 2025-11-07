# Social-Platforms-sample-Database

<img src ="assets/database-hero.png">

---

This package contains a MySQL-compatible sample database for a social media platform

## Will try to reverse and create the frontend later

## Quick Setup (MySQL) if wont mind

1. Create a database:
   ```sql
   CREATE DATABASE social_platforms;
   USE social_platforms;
   ```

2. Run the SQL file:
   ```bash
   mysql -u your_user -p social_platforms < SocialConnectDB.sql
   ```

3. You can then query tables, e.g.:
   ```sql
   SELECT * FROM Users LIMIT 10;
   ```

## You know what
- The SQL is written for MySQL / MariaDB (InnoDB engine).
- The `Likes` table uses a polymorphic design (`target_type`, `target_id`) — in production consider splitting to `PostLikes` and `CommentLikes` or adding triggers to enforce referential integrity.
- The sample data is minimal and meant for quick testing / UI prototyping.

---

_Beauttah_
