;;;; png-pure.asd — a pure Common Lisp PNG encoder.
(asdf:defsystem :png-pure
  :description "Pure-CL PNG encoder: 8-bit greyscale, grey+alpha, RGB and RGBA scanlines
to a PNG byte vector or file.  The DEFLATE/zlib compression, CRC-32 and Adler-32 come
from cram; no FFI, no other dependency.  The decoder lives in pigment."
  :license "MIT"
  :depends-on (:cram)
  :components ((:module "src"
                :serial t
                :components ((:file "packages")
                             (:file "encode"))))
  :in-order-to ((test-op (test-op "png-pure/test"))))

;;; The round trip decodes with pigment, an independent decoder in the org.
(asdf:defsystem :png-pure/test
  :depends-on (:png-pure :pigment)
  :components ((:module "t" :components ((:file "roundtrip"))))
  ;; RUN signals an error on a failure: test-op ignores what PERFORM returns.
  :perform (test-op (o c) (uiop:symbol-call :png-pure.test :run)))
