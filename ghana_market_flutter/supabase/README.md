# Supabase Feed Backend

The social commerce feed uses Supabase for product-linked posts, media storage, likes, saves, reports, and ranking fields.

Run `feed_schema.sql` in the Supabase SQL editor. The schema enforces the important v1 trust rules:

- `product_id` is required.
- Every post must point to an active product owned by the seller.
- Only verified sellers can insert feed posts.
- Duplicate daily posts for the same seller/product are blocked.
- Flagged posts are hidden from the public feed.
- Media is stored in the `feed-media` bucket.
