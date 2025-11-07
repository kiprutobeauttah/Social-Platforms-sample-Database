# DESCRIPTION - How integration is achieved

This document explains how the tables integrate and how data flows in the SocialConnectDB.

## Core Entities
- `Users` represents registered accounts. Most tables reference `Users.user_id`.
- `Posts` contains user-generated posts. Each post is owned by a user (`user_id` FK).
- `Comments` are attached to `Posts`. Comments reference both `Posts.post_id` and `Users.user_id`; they also allow threaded replies via `parent_comment_id`.
- `Messages` store one-to-one chat messages between users. Each message references sender and receiver (`Users.user_id`).
- `Friendships` models social connections; uniqueness constraint ensures a single pair record regardless of direction.
- `Likes` is polymorphic and can target either posts or comments; it references the liking user and records reaction type.
- `Notifications` alert users about events; `triggered_by` points to the user that caused the notification (nullable for system notifications).


---
<img src ="ER_Diagram.png">
---

## Typical flows

### Creating a post
1. User creates a row in `Posts` with `user_id`.
2. The application increments `Users` activity and may publish notifications (insert into `Notifications`) for followers.

### Liking a post
1. Insert into `Likes` with `target_type='post'` and `target_id=post_id`.
2. Optionally update `Posts.likes_count` (denormalized) and generate a `Notifications` row for the post owner.

### Commenting
1. Insert into `Comments` with `post_id`, `user_id`, and `content`.
2. Increment `Comments_count` on the post (denormalized).
3. Create a `Notifications` row for the post owner and optionally for parent comment owner.

### Messaging
1. Insert into `Messages` with `sender_id`, `receiver_id`, and `conversation_id`.
2. Use `Notifications` to inform the receiver.
3. Messages may be grouped by `conversation_id` in the application layer.

## Integration tips
- **Referential integrity:** Polymorphic `Likes` cannot be enforced by standard FKs. Use triggers or separate tables for stricter enforcement.
- **Denormalization:** Fields like `likes_count` and `comments_count` are denormalized for read-speed; maintain them transactionally or via background jobs.
- **Indexes:** Add indexes on `Posts(user_id)`, `Comments(post_id)`, `Messages(conversation_id)`, `Friendships(requester_id, receiver_id)` for performance.
- **Soft deletes:** Consider adding `deleted_at` TIMESTAMP NULL columns for soft-delete patterns.
- **Privacy & security:** Store password hashes (bcrypt/argon2). Sanitize content to prevent XSS and rate-limit actions to prevent abuse.

