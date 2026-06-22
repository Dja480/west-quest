"""Build a runtime-safe version of the existing armadillo sheet.

The source art has a few pose fragments which bleed into the neighbouring
192x320 cell.  This keeps the largest connected sprite component per cell,
removes the detached spill fragments, anchors rolls and attacks to the normal
walk pose, and replaces the detached slash-only cell with a normal attack pose.
It does not draw or import new character art.
"""

from pathlib import Path
from collections import deque
from PIL import Image


ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "assets" / "sprites" / "armadillo" / "armadillo_directional_sheet_padded.png"
OUTPUT = ROOT / "assets" / "sprites" / "armadillo" / "armadillo_directional_sheet_safe.png"
CELL_WIDTH = 192
CELL_HEIGHT = 320
COLUMNS = 11
ROWS = 4


def largest_component_bounds(cell: Image.Image) -> tuple[int, int, int, int]:
    """Return the bounds of the largest non-transparent 8-connected component."""
    alpha = cell.getchannel("A")
    pixels = alpha.load()
    seen: set[tuple[int, int]] = set()
    largest: list[tuple[int, int]] = []

    for y in range(CELL_HEIGHT):
        for x in range(CELL_WIDTH):
            if (x, y) in seen or pixels[x, y] < 16:
                continue
            stack = [(x, y)]
            seen.add((x, y))
            component: list[tuple[int, int]] = []
            while stack:
                cx, cy = stack.pop()
                component.append((cx, cy))
                for dx, dy in ((-1, -1), (-1, 0), (-1, 1), (0, -1), (0, 1), (1, -1), (1, 0), (1, 1)):
                    nx, ny = cx + dx, cy + dy
                    if (
                        0 <= nx < CELL_WIDTH
                        and 0 <= ny < CELL_HEIGHT
                        and (nx, ny) not in seen
                        and pixels[nx, ny] >= 16
                    ):
                        seen.add((nx, ny))
                        stack.append((nx, ny))
            if len(component) > len(largest):
                largest = component

    if not largest:
        return (0, 0, 0, 0)
    xs, ys = zip(*largest)
    # Two transparent pixels keep anti-aliased outlines while excluding detached bits.
    return (max(min(xs) - 2, 0), max(min(ys) - 2, 0), min(max(xs) + 3, CELL_WIDTH), min(max(ys) + 3, CELL_HEIGHT))


def main() -> None:
    source = Image.open(SOURCE).convert("RGBA")
    safe = Image.new("RGBA", source.size, (0, 0, 0, 0))

    for row in range(ROWS):
        source_cells = [
            source.crop((column * CELL_WIDTH, row * CELL_HEIGHT, (column + 1) * CELL_WIDTH, (row + 1) * CELL_HEIGHT))
            for column in range(COLUMNS)
        ]
        bounds = [largest_component_bounds(cell) for cell in source_cells]
        walk_bounds = bounds[0]
        target_center_x = (walk_bounds[0] + walk_bounds[2]) // 2
        target_bottom_y = walk_bounds[3]

        for column in range(COLUMNS):
            # Column 9 is a slash-only fragment in this source sheet. The player
            # controller uses its drawn VFX instead, so retain the preceding pose.
            source_column = 8 if column == 9 else column
            cell = source_cells[source_column]
            left, top, right, bottom = bounds[source_column]
            pose = cell.crop((left, top, right, bottom))

            # Walk poses retain their authored stride. Rolls and attacks share the
            # walk pose's feet/centre anchor so they cannot slide between cells.
            if column <= 3:
                destination_x = left
                destination_y = top
            else:
                destination_x = target_center_x - pose.width // 2
                destination_y = target_bottom_y - pose.height

            safe.alpha_composite(
                pose,
                (column * CELL_WIDTH + destination_x, row * CELL_HEIGHT + destination_y),
            )

    safe.save(OUTPUT)
    print(OUTPUT)


if __name__ == "__main__":
    main()
