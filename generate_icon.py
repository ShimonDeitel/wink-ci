from PIL import Image, ImageDraw

SIZE = 1024
img = Image.new("RGB", (SIZE, SIZE), "#0E2121")
draw = ImageDraw.Draw(img)

cx, cy = SIZE // 2, SIZE // 2 + 90

# Lock body: rounded rectangle filling most of the tile.
body_w, body_h = 700, 560
bx0 = cx - body_w // 2
by0 = cy - 40
draw.rounded_rectangle([bx0, by0, bx0 + body_w, by0 + body_h], radius=68, fill="#EF6753")

# Lock shackle (thick rounded arc), overlapping down into the body top edge
# so the two shapes visually connect with no gap.
shackle_w = 400
shackle_h = 400
sx0 = cx - shackle_w // 2
sy0 = by0 - shackle_h // 2 - 40
sx1 = cx + shackle_w // 2
sy1 = sy0 + shackle_h
draw.arc([sx0, sy0, sx1, sy1], start=180, end=360, fill="#EFCC92", width=92)

# Keyhole: circle + trapezoid, cut out in background color.
key_cx, key_cy = cx, by0 + 190
draw.ellipse([key_cx - 55, key_cy - 55, key_cx + 55, key_cy + 55], fill="#0E2121")
draw.polygon([
    (key_cx - 30, key_cy + 20),
    (key_cx + 30, key_cy + 20),
    (key_cx + 55, key_cy + 190),
    (key_cx - 55, key_cy + 190),
], fill="#0E2121")

img.save("/tmp/wink_icon.png")
print("saved")
