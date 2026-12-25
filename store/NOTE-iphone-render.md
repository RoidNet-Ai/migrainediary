# The iPhone set is not reproducible, and its headline sizes depended on render order

Written 25 December 2026, after the copy was moved into `store/sheet_config.py` and
every set was re-rendered and diffed against what is committed.

## What was measured

- Play, 16 frames: re-render byte-identical.
- iPad, 20 frames: re-render byte-identical, once the crop rows moved out of a shell
  command and into `tools/apple_ipad.py`.
- iPhone, 20 frames: 9 identical, 11 different.

The differences are not noise. `en-US` frame 4 changes 1.5% of its pixels, all in the
headline band (y 277-505) - a different fitted headline size. `ar` frame 8 changes
pixels down to y 2638, because a taller headline moves the card and the caption with
it.

## Why

`fit()` in `tools/apple_frames.py` sets the shared module attributes `HEAD_SIZE`,
`HEAD_PITCH`, `SUB_TOP`, `RTL_HEAD_SIZE`, `RTL_HEAD_PITCH` and `RTL_SUB_GAP` for the
frame it is sizing, and never restores them. So a frame rendered as part of a set
inherited the sizes of every frame before it, and the same frame rendered alone came
out different. The committed set was produced by that renderer, which is why a
deterministic renderer disagrees with it.

## What is deliberately not done

The delivered frames are approved and shipped to review. Re-rendering them
deterministically would change the typography of eleven accepted frames, which is a
re-review rather than a cleanup. The fix belongs with the next change the review asks
for, so it arrives as part of something wanted instead of as a surprise about frames
already approved.

The deterministic fix itself is on the branch `store/apple-render-deterministic`: it
snapshots those six values at import and restores them before every frame, and with it
a single-frame render equals the same frame inside a set.

## For whoever touches this set next

Re-render the whole set and diff before believing anything about it. A single frame
regenerated on its own will not match the set until the fix above is in, and a set
whose frames were each made by a separate command has no single render that produces
it.
