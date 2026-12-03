# sRGB hex to OKLCH, after Björn Ottosson (https://bottosson.github.io/posts/oklab/)
module Oklch
  module_function

  def from_hex(hex)
    r, g, b = hex.delete_prefix("#").scan(/../).map { linear(it.to_i(16) / 255.0) }

    l = Math.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b)
    m = Math.cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b)
    s = Math.cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b)

    lightness = 0.2104542553 * l + 0.793617785 * m - 0.0040720468 * s
    a = 1.9779984951 * l - 2.428592205 * m + 0.4505937099 * s
    bb = 0.0259040371 * l + 0.7827717662 * m - 0.808675766 * s

    chroma = Math.sqrt(a * a + bb * bb)
    hue = Math.atan2(bb, a) * 180 / Math::PI
    hue += 360 if hue.negative?
    hue = 0 if chroma < 0.0002

    "oklch(#{fmt(lightness * 100, 2)}% #{fmt(chroma, 4)} #{fmt(hue, 2)})"
  end

  def linear(c) = (c <= 0.04045) ? c / 12.92 : ((c + 0.055) / 1.055)**2.4

  def fmt(value, digits)
    rounded = value.round(digits)
    (rounded == rounded.to_i) ? rounded.to_i.to_s : rounded.to_s
  end
end
