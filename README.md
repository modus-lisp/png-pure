# png-pure

A **pure Common Lisp PNG encoder**. No FFI, no libpng. The inverse of
[pigment](../pigment)'s PNG decoder.

It takes an interleaved 8-bit octet vector and writes a PNG. The DEFLATE/zlib
stream, CRC-32 and Adler-32 come from [cram](../cram).

## API

```lisp
(asdf:load-system :png-pure)

;; PIXELS: (unsigned-byte 8) vector of WIDTH*HEIGHT*CHANNELS bytes, top row first.
(png-pure:encode-png pixels width height :channels 3)    ; -> octet vector
(png-pure:write-png-file pixels width height "out.png" :channels 4) ; -> "out.png"
```

| `:channels` | colour type |
| ----------- | ----------- |
| 1 | greyscale (0) |
| 2 | grey + alpha (4) |
| 3 | RGB (2) — the default |
| 4 | RGBA (6) |

Bit depth is always 8. Every scanline uses filter type 0 (None).

## Tests

```sh
bin/test
# png-pure: every test passed
```

Encodes 8 images across all four channel counts, including 1x1, 1x300, 300x1 and
640x360, and decodes each with `pigment:decode-image-bytes`. It passes only if the
decoded RGBA matches exactly; the exit code is 0 only then. The suite is the
`png-pure/test` system (`t/roundtrip.lisp`), so `(asdf:test-system "png-pure")` runs it
in an image too. It needs pigment and its siblings (scribe, stencil, webp-pure, gesso,
brotli-pure, reel) checked out beside this repo.

`bin/test` is a Lisp file that runs on `$LISP` (default `sbcl`): `LISP=modus bin/test`.

The test also writes sample PNGs to `t/out-*.png`. These are generated output and are
gitignored. An independent check with Python's `zlib` confirmed the chunk CRCs, the
zlib stream, and the scanline layout on those files.

Two demos in `t/` are run by hand, not by `bin/test`: they need Quicklisp's `lispqr`,
and `ln-invoice.lisp` needs cl-payments. Both expect the author's workspace paths.

```sh
$LISP --script t/qr-show.lisp [TEXT] [OUT.png]      # a QR code as a greyscale PNG
$LISP --script t/ln-invoice.lisp [OUT.png]          # a signed BOLT11 invoice and its QR
```

## Status

| Piece | State |
| ----- | ----- |
| Encode: greyscale, grey+alpha, RGB, RGBA, 8-bit | done, round-trip verified |
| Compression | cram's `zlib-compress` (fixed-Huffman LZ77) |
| Interlacing, palette (colour type 3), 16-bit | not implemented |
| Filters other than None | not implemented (output is valid, just not smaller) |

## License

MIT. See `LICENSE`.
