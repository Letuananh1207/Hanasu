"""Dựng ảnh gốc icon ứng dụng + màn khởi động Hanasu (design 2026-12-08.6, artboard `AppIcon`).

Chữ 話 Noto Sans JP 700, cỡ chữ = 55 % cạnh, căn giữa theo nét mực. Chạy lại khi thiết kế đổi:
    python tool/make_branding.py
rồi `dart run flutter_launcher_icons` và `dart run flutter_native_splash:create`.
"""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
FONT = ROOT / 'assets/fonts/NotoSansJP-Variable.ttf'
OUT = ROOT / 'assets/branding'
GLYPH = '話'
DARK = (0x1A, 0x1A, 0x1A, 255)   # textPrimary
WHITE = (255, 255, 255, 255)      # onPrimary
CLEAR = (0, 0, 0, 0)
EM = 0.55                         # cỡ chữ / cạnh icon


def font(px: int) -> ImageFont.FreeTypeFont:
    f = ImageFont.truetype(str(FONT), px)
    f.set_variation_by_axes([700])
    return f


def glyph(canvas: Image.Image, center: tuple[float, float], em_px: int, color) -> None:
    """Vẽ chữ, tâm nét mực đặt tại [center]."""
    f = font(em_px)
    d = ImageDraw.Draw(canvas)
    l, t, r, b = d.textbbox((0, 0), GLYPH, font=f)
    x = center[0] - (l + r) / 2
    y = center[1] - (t + b) / 2
    d.text((x, y), GLYPH, font=f, fill=color)


def icon(side: int, radius: int = 0) -> Image.Image:
    img = Image.new('RGBA', (side, side), CLEAR)
    ImageDraw.Draw(img).rounded_rectangle((0, 0, side - 1, side - 1), radius=radius, fill=DARK)
    glyph(img, (side / 2, side / 2), round(side * EM), WHITE)
    return img


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    # iOS + Android cũ: vuông kín nền, hệ thống tự bo.
    icon(1024).convert('RGB').save(OUT / 'app_icon_1024.png')

    # Android adaptive 108 dp: lớp trước chỉ có chữ; cỡ chữ theo phần nhìn thấy 72 dp → nằm gọn vùng an toàn 66 dp.
    side = 1024
    visible = side * 72 / 108
    fg = Image.new('RGBA', (side, side), CLEAR)
    glyph(fg, (side / 2, side / 2), round(visible * EM), WHITE)
    fg.save(OUT / 'app_icon_foreground.png')
    # Đơn sắc Android 13: cùng hình chữ, hệ thống tự tô màu.
    fg.save(OUT / 'app_icon_monochrome.png')

    # Màn khởi động: icon 56 dp bo 14 ở giữa nền trắng — ảnh @4x (224 px).
    icon(224, radius=56).save(OUT / 'splash_icon.png')
    # Android 12+: ô icon 288 dp (vùng tròn 192 dp) — icon 56 dp ở giữa, @4x.
    s12 = Image.new('RGBA', (1152, 1152), CLEAR)
    s12.alpha_composite(icon(224, radius=56), (464, 464))
    s12.save(OUT / 'splash_icon_android12.png')


if __name__ == '__main__':
    main()
