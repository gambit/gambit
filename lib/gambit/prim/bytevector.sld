;;;============================================================================

;;; File: "bytevector.sld"

;;; Copyright (c) 1994-2026 by Marc Feeley, All Rights Reserved.

;;;============================================================================

;;; Bytevector operations.

(define-library (bytevector)

  (namespace "##")

  (export

;; r7rs

bytevector
bytevector-append
bytevector-copy
bytevector-copy!
bytevector-length
bytevector-u8-ref
bytevector-u8-set!
bytevector?
make-bytevector

))

;;;============================================================================
