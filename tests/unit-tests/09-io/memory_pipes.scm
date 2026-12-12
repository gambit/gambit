(include "#.scm")

;; Each endpoint receives the other endpoint's output.  Write both ways
;; before reading so a loopback implementation would return swapped data.
(test-equal
 '(right left)
 (receive (a b) (open-vector-pipe)
   (write 'left a)
   (write 'right b)
   (force-output a)
   (force-output b)
   (let ((received (list (read a) (read b))))
     (close-port a)
     (close-port b)
     received)))

(test-equal
 '(#\y #\x)
 (receive (a b) (open-string-pipe)
   (write-char #\x a)
   (write-char #\y b)
   (force-output a)
   (force-output b)
   (let ((received (list (read-char a) (read-char b))))
     (close-port a)
     (close-port b)
     received)))

(test-equal
 '(255 0)
 (receive (a b) (open-u8vector-pipe)
   (write-u8 0 a)
   (write-u8 255 b)
   (force-output a)
   (force-output b)
   (let ((received (list (read-u8 a) (read-u8 b))))
     (close-port a)
     (close-port b)
     received)))
