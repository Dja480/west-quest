"""Create a small, transparent four-frame walk/bob atlas from each original enemy sprite.

The AI animation service timed out. This deterministic fallback keeps each enemy
animated in-game without altering the original artwork or introducing unrelated
sheet fragments. Each frame applies a small stride offset and a soft ground shadow.
"""

from pathlib import Path
from PIL import Image, ImageDraw


ROOT = Path(__file__).resolve().parents[1]
ASSETS = (
    ("desert_skink_raider_base_frame_0.png", "desert_skink_raider_walk_fallback.png"),
    ("armoured_boar_guard_base_frame_0.png", "armoured_boar_guard_walk_fallback.png"),
    ("corrupted_stone_tortoise_base_frame_0.png", "corrupted_stone_tortoise_walk_fallback.png"),
)
OFFSETS = ((0, 0), (1, -2), (0, 0), (-1, 2))


def make_atlas(source_name: str, output_name: str) -> None:
    source_path = ROOT / "assets" / "generated" / source_name
    output_path = ROOT / "assets" / "generated" / output_name
    sprite = Image.open(source_path).convert("RGBA")
    width, height = sprite.size
    atlas = Image.new("RGBA", (width * len(OFFSETS), height), (0, 0, 0, 0))

    for index, (x_offset, y_offset) in enumerate(OFFSETS):
        frame = Image.new("RGBA", sprite.size, (0, 0, 0, 0))
        shadow = Image.new("RGBA", sprite.size, (0, 0, 0, 0))
        draw = ImageDraw.Draw(shadow)
        shadow_width = max(18, width // 3)
        shadow_height = max(6, height // 14)
        shadow_x = (width - shadow_width) // 2
        shadow_y = height - shadow_height - 12
        draw.ellipse(
            (shadow_x, shadow_y, shadow_x + shadow_width, shadow_y + shadow_height),
            fill=(12, 14, 10, 76),
        )
        frame.alpha_composite(shadow)
        frame.alpha_composite(sprite, (x_offset, y_offset))
        atlas.alpha_composite(frame, (index * width, 0))

    atlas.save(output_path)
    print(output_path)


if __name__ == "__main__":
    for source, output in ASSETS:
        make_atlas(source, output)
