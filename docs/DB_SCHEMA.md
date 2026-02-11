# Database schema (DBML)

See `db/schema.dbml` for the DBML representation used to design the social features (users, posts, follows).

- users: user documents stored in `users` collection
- posts: posts stored in `posts` collection and reference `users` via `user_id`
- follows: follows stored in `follows` collection with fields `following_user_id` and `followed_user_id`.

Examples and mapping are implemented in `lib/models` and `lib/services/social_service.dart`.
