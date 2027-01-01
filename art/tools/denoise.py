"""Takes the noise out of baked light.

A light map is a patchwork: pieces that touch in the picture can be far apart in the room. So this
only mixes texels that are close to each other on the same surface, however small its piece is.
"""

import numpy as np

KERNEL = ((0, 1, 0.5), (0, -1, 0.5), (1, 0, 0.5), (-1, 0, 0.5),
          (1, 1, 0.25), (1, -1, 0.25), (-1, 1, 0.25), (-1, -1, 0.25))
SAME_WAY = 12  # How much two normals have to agree.
SAME_PLANE = 0.03  # Metres.
DARK = 0.003  # Less light than this only falls on texels that are inside something.


class Surface:
    """Where each texel is in the room and which way it faces."""

    def __init__(self, place, normal):
        self.place = place
        self.normal = normal
        self.known = np.abs(np.linalg.norm(normal, axis=2) - 1.0) < 0.1
        self.texel = self._texel_size()

    def _texel_size(self):
        both = self.known[:, 1:] & self.known[:, :-1]
        apart = np.linalg.norm(self.place[:, 1:] - self.place[:, :-1], axis=2)[both]
        return float(np.median(apart))


def smooth(light, surface, steps, contrast=None):
    """Mixes each texel with its neighbours, in a round for each of `steps`, the texels between them.

    Wide rounds come first, so that narrow ones even out the pattern that those leave.

    With a `contrast`, texels whose light differs by more than that share are left out, which keeps
    the edges of shadows. What counts is the light around a texel, as its own is noisy.
    """
    light = np.where(surface.known[..., None], light, 0.0).astype(np.float32)
    around = smooth(light, surface, (1,)).mean(axis=2) if contrast else None
    for step in steps:
        total = light.copy()
        weights = surface.known.astype(np.float32)
        for down, right, share in KERNEL:
            here, there = _overlap(light.shape, down * step, right * step)
            near = share * _likeness(surface, here, there, step)
            if contrast:
                near *= _as_bright(around[here], around[there], contrast)
            total[here] += light[there] * near[..., None]
            weights[here] += near
        light = total / np.maximum(weights, 1e-6)[..., None]
    return light


def fill(light, known, rounds):
    """Spreads the light at the edges of pieces into the gaps, which the game's filter reads too."""
    light = np.where(known[..., None], light, 0.0).astype(np.float32)
    known = known.copy()
    for _ in range(rounds):
        total = np.zeros_like(light)
        weights = np.zeros(known.shape, np.float32)
        for down, right, share in KERNEL:
            here, there = _overlap(light.shape, down, right)
            total[here] += light[there] * (known[there] * share)[..., None]
            weights[here] += known[there] * share
        new = ~known & (weights > 0.0)
        light[new] = total[new] / weights[new][:, None]
        known |= new
    return light


def is_lit(light, surface):
    """Leaves out texels inside other things. They are black and would darken what is next to them."""
    return surface.known & (light.max(axis=2) > DARK)


def _likeness(surface, here, there, step):
    """How much two texels belong together, from 0 to 1."""
    apart = surface.place[there] - surface.place[here]
    agree = np.einsum("ijk,ijk->ij", surface.normal[here], surface.normal[there])
    off_plane = np.einsum("ijk,ijk->ij", surface.normal[here], apart)
    reach = 2.0 * step * surface.texel
    near = np.einsum("ijk,ijk->ij", apart, apart) < reach * reach
    both = surface.known[here] & surface.known[there] & near
    flat = np.exp(-np.square(off_plane / (SAME_PLANE + 0.15 * step * surface.texel)))
    return np.where(both, np.clip(agree, 0.0, 1.0) ** SAME_WAY * flat, 0.0).astype(np.float32)


def _as_bright(a, b, contrast):
    return np.exp(-np.square((a - b) / (contrast * (a + b) * 0.5 + 0.01)))


def _overlap(shape, down, right):
    """Two views of a picture: one of texels, one of their neighbours that far away."""
    def spans(size, by):
        return slice(max(0, -by), size - max(0, by)), slice(max(0, by), size + min(0, by))
    rows, columns = spans(shape[0], down), spans(shape[1], right)
    return (rows[0], columns[0]), (rows[1], columns[1])
