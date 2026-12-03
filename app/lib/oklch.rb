module Oklch
  LMS_FROM_LINEAR_SRGB = [
    [0.4122214708, 0.5363325363, 0.0514459929],
    [0.2119034982, 0.6806995451, 0.1073969566],
    [0.0883024619, 0.2817188376, 0.6299787005]
  ].freeze

  OKLAB_FROM_CUBE_ROOT_LMS = [
    [0.2104542553, 0.793617785, -0.0040720468],
    [1.9779984951, -2.428592205, 0.4505937099],
    [0.0259040371, 0.7827717662, -0.808675766]
  ].freeze

  ACHROMATIC_BELOW_CHROMA = 0.0002

  module_function

  def from_hex(hex)
    linear_rgb = hex.delete_prefix("#").scan(/../).map { linear(it.to_i(16) / 255.0) }
    lms = multiply(LMS_FROM_LINEAR_SRGB, linear_rgb).map { Math.cbrt(it) }
    lightness, a, b = multiply(OKLAB_FROM_CUBE_ROOT_LMS, lms)
    chroma = Math.sqrt(a * a + b * b)

    "oklch(#{css_number(lightness * 100, 2)}% #{css_number(chroma, 4)} #{css_number(hue(a, b, chroma), 2)})"
  end

  def hue(a, b, chroma)
    return 0 if chroma < ACHROMATIC_BELOW_CHROMA

    Math.atan2(b, a) * 180 / Math::PI % 360
  end

  def multiply(matrix, vector) = matrix.map { |row| row.zip(vector).sum { |m, v| m * v } }

  def linear(channel) = (channel <= 0.04045) ? channel / 12.92 : ((channel + 0.055) / 1.055)**2.4

  def css_number(value, digits)
    rounded = value.round(digits)
    (rounded == rounded.to_i) ? rounded.to_i.to_s : rounded.to_s
  end
end
