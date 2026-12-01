;;;; t/roundtrip.lisp — encode with png-pure, decode with pigment, compare pixels exactly.
;;;; Also writes sample files to t/out-*.png for an independent oracle (python zlib/struct).
;;;; RUN signals an error if any image fails: test-op ignores what PERFORM returns.

(defpackage #:png-pure.test (:use #:cl) (:export #:run))
(in-package #:png-pure.test)

(defun pattern (w h ch)
  (let ((v (make-array (* w h ch) :element-type '(unsigned-byte 8)))
        (rs (make-random-state t)))
    (dotimes (y h v)
      (dotimes (x w)
        (dotimes (c ch)
          (setf (aref v (+ (* (+ (* y w) x) ch) c))
                (logand 255 (+ (* x (1+ c)) (* y 7) (* c 40)
                               (if (zerop (mod (+ x y) 5)) 0 (random 3 rs))))))))))

(defun to-rgba (px w h ch)
  "Expand PX (CH channels per pixel) to RGBA octets; opaque alpha when absent."
  (let ((out (make-array (* w h 4) :element-type '(unsigned-byte 8))))
    (dotimes (i (* w h) out)
      (flet ((src (c) (aref px (+ (* i ch) c)))
             (dst (c v) (setf (aref out (+ (* i 4) c)) v)))
        (ecase ch
          (1 (dst 0 (src 0)) (dst 1 (src 0)) (dst 2 (src 0)) (dst 3 255))
          (2 (dst 0 (src 0)) (dst 1 (src 0)) (dst 2 (src 0)) (dst 3 (src 1)))
          (3 (dst 0 (src 0)) (dst 1 (src 1)) (dst 2 (src 2)) (dst 3 255))
          (4 (dst 0 (src 0)) (dst 1 (src 1)) (dst 2 (src 2)) (dst 3 (src 3))))))))

(defun check (w h ch)
  "Round-trip one W x H image with CH channels; true when the pixels match."
  (let* ((px (pattern w h ch))
         (bytes (png-pure:encode-png px w h :channels ch))
         (img (pigment:decode-image-bytes bytes "image/png"))
         (ok (and img
                  (= (pigment::img-w img) w)
                  (= (pigment::img-h img) h)
                  (equalp (coerce (pigment::img-rgba img) '(vector (unsigned-byte 8)))
                          (to-rgba px w h ch)))))
    (format t "~&  ~:[FAIL~;ok  ~]  ~Dx~D ch=~D bytes=~D~%" ok w h ch (length bytes))
    ok))

(defun run ()
  (format t "~&=== png-pure round trip ===~%")
  (let ((fails (loop for (w h ch) in '((1 1 3) (37 23 1) (64 64 2) (200 90 3)
                                       (33 17 4) (1 300 3) (300 1 4) (640 360 3))
                     count (not (check w h ch)))))
    (dolist (spec '((64 48 3) (1 1 1) (300 200 4)))
      (destructuring-bind (w h ch) spec
        (png-pure:write-png-file
         (pattern w h ch) w h
         (namestring (asdf:system-relative-pathname
                      "png-pure" (format nil "t/out-~Dx~D-c~D.png" w h ch)))
         :channels ch)))
    (when (plusp fails) (error "png-pure round trip: ~d failures" fails))
    t))
