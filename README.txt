SHADOW SELF - asset pack
- Texture filter: Nearest. Window: 1280 x 720.
- Character frames are 128x128, side by side. Use the *_enraged sheets while lit.
- lamp_post.png is 96x256. light_cone.png is 384x512; scale its height to about 0.42
  so it reaches from the lamp head to the ground.
- Give each lamp an Area2D + CollisionPolygon2D matching the cone, group "lamp".
- Heartbeat files: set Loop Mode to Forward in the Import tab.
- Keep the player's speed above 2 x slow_speed if the light should be escapable.
